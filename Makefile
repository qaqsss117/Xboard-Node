VERSION ?= $(shell git describe --tags --always --dirty 2>/dev/null || echo dev)#用git提交历史生成版本号
BUILD_TIME ?= $(shell date -u +%Y-%m-%dT%H:%M:%SZ)#生成构建时间，为ISO8601格式，世界协调时
#海象赋值号是初始化立即赋值，这个不是?=条件赋值，不会等到使用的时候才求值
#-s 去掉符号表 -w 去掉调试信息二者一起可以显著减少二进制体积，代价是调试能力下降，因为Delve/gdb无法很好的断点调试，panic栈的行号等信息可能不完整
#-X main.buildTime = $(BUILD_TIME) 给main包中的buildTime变量赋值为BUILD_TIME的值，要求Go代码里有未初始化或者初始化为字符串常量的包级变量
LDFLAGS := -s -w -X main.version=$(VERSION) -X main.buildTime=$(BUILD_TIME) -X main.commit=$(shell git rev-parse --short HEAD 2>/dev/null || echo unknown)

.PHONY: build clean test docker install build-linux build-linux-arm64 build-all

# 为当前平台构建
build:
    #go支持条件编译，with_quic with_utls with_wireguard with_acme with_clash_api是源代码里有写的条件编译标签，在带tag编译的时候就会启用这些源码
	go build -ldflags "$(LDFLAGS)" -tags "with_quic with_utls with_wireguard with_clash_api" -o xboard-node ./cmd/xboard-node
	go build -ldflags "$(LDFLAGS)" -o xbctl ./cmd/xbctl
# 为amd64平台的Linux构建
build-linux:
	CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -ldflags "$(LDFLAGS)" -tags "with_quic with_utls with_wireguard with_acme with_clash_api" -o xboard-node-linux-amd64 ./cmd/xboard-node
	CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -ldflags "$(LDFLAGS)" -o xbctl-linux-amd64 ./cmd/xbctl

# 为arn64平台的Linux构建
build-linux-arm64:
	CGO_ENABLED=0 GOOS=linux GOARCH=arm64 go build -ldflags "$(LDFLAGS)" -tags "with_quic with_utls with_wireguard with_acme with_clash_api" -o xboard-node-linux-arm64 ./cmd/xboard-node
	CGO_ENABLED=0 GOOS=linux GOARCH=arm64 go build -ldflags "$(LDFLAGS)" -o xbctl-linux-arm64 ./cmd/xbctl

# 为所有平台构建
build-all: build-linux build-linux-arm64

# 运行测试
test:
	go test -v -race -count=1 ./internal/...

# 清理构建期中间产物
clean:
	rm -f xboard-node xbctl xboard-node-linux-* xbctl-linux-*

# 构建docker镜像
docker:
	docker build -t xboard-node:$(VERSION) -t xboard-node:latest .

# 安装到系统 (单节点, 旧版兼容)
install: build
	sudo cp xboard-node /usr/local/bin/
	sudo cp xbctl /usr/local/bin/
	sudo mkdir -p /etc/xboard-node
	@if [ ! -f /etc/xboard-node/config.yml ]; then \
		sudo cp config.yml.example /etc/xboard-node/config.yml; \
		echo "Config copied to /etc/xboard-node/config.yml - please edit it"; \
	fi
