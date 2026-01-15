package main

import (
	"context"
	v1 "dataservice/pkg/config/v1"
	"dataservice/pkg/util/log"
	"dataservice/server"
)

func main() {
	cfg := &v1.ServerConfig{
		Auth:     v1.AuthServerConfig{Method: v1.AuthMethodToken, Token: "3h3akqq64c"},
		BindPort: 15000,
	}
	cfg.Complete()
	log.InitLogger(cfg.Log.To, cfg.Log.Level, int(cfg.Log.MaxDays), cfg.Log.DisablePrintColor)
	svr, err := server.NewService(cfg)
	if err != nil {
		panic(err)
	}
	log.Infof("datas started successfully")
	svr.Run(context.Background())
	return
}
