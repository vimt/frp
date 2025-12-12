export PATH := $(PATH):`go env GOPATH`/bin
export GO111MODULE=on
LDFLAGS := -s -w

all: env fmt build

build: datas datac

env:
	@go version

# compile assets into binary file
file:
	rm -rf ./assets/datas/static/*
	rm -rf ./assets/datac/static/*
	cp -rf ./web/datas/dist/* ./assets/datas/static
	cp -rf ./web/datac/dist/* ./assets/datac/static

fmt:
	go fmt ./...

fmt-more:
	gofumpt -l -w .

gci:
	gci write -s standard -s default -s "prefix(dataservice/)" ./

vet:
	go vet ./...

datas:
	env CGO_ENABLED=0 go build -trimpath -ldflags "$(LDFLAGS)" -tags datas -o bin/datas ./cmd/datas

datac:
	env CGO_ENABLED=0 go build -trimpath -ldflags "$(LDFLAGS)" -tags datac -o bin/datac ./cmd/datac

dataservice:
	env CGO_ENABLED=0 go build --trimpath -ldflags "$(LDFLAGS)" -tags datac -o bin/dataservice ./cmd/dataservice

test: gotest

gotest:
	go test -v --cover ./assets/...
	go test -v --cover ./cmd/...
	go test -v --cover ./client/...
	go test -v --cover ./server/...
	go test -v --cover ./pkg/...

e2e:
	./hack/run-e2e.sh

e2e-trace:
	DEBUG=true LOG_LEVEL=trace ./hack/run-e2e.sh

e2e-compatibility-last-datac:
	if [ ! -d "./lastversion" ]; then \
		TARGET_DIRNAME=lastversion ./hack/download.sh; \
	fi
	DATAC_PATH="`pwd`/lastversion/datac" ./hack/run-e2e.sh
	rm -r ./lastversion

e2e-compatibility-last-datas:
	if [ ! -d "./lastversion" ]; then \
		TARGET_DIRNAME=lastversion ./hack/download.sh; \
	fi
	DATAS_PATH="`pwd`/lastversion/datas" ./hack/run-e2e.sh
	rm -r ./lastversion

alltest: vet gotest e2e
	
clean:
	rm -f ./bin/datac
	rm -f ./bin/datas
	rm -rf ./lastversion
