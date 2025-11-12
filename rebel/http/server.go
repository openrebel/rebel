package http

import (
	"embed"
	"fmt"
	"io/fs"
	"net/http"
)

//go:embed static/*
var embedded embed.FS

func Initialize() {
	subFS, err := fs.Sub(embedded, "static")
	if err != nil {
		panic(fmt.Errorf("failed to initialize embedded FS: %w", err))
	}

	var mux *http.ServeMux = http.NewServeMux()
	mux.Handle("/", http.FileServer(http.FS(subFS)))

	mux.HandleFunc("/hi", rootHandler)

	var server *http.Server = &http.Server{
		Addr:    "127.0.0.1:80",
		Handler: mux,
	}

	if err := server.ListenAndServe(); err != nil && err != http.ErrServerClosed {
		fmt.Printf("Server error: %v\n", err)
	}
}

func rootHandler(w http.ResponseWriter, r *http.Request) {
	fmt.Println("Received...")
	fmt.Fprintln(w, "payload")
}
