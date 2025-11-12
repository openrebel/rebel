package main

import "rebel/http"

var versionString string

func main() {
	println("  ____      _          _ ")
	println(" |  _ \\ ___| |__   ___| |")
	println(" | |_) / _ \\ '_ \\ / _ \\ |")
	println(" |  _ <  __/ |_) |  __/ |")
	println(" |_| \\_\\___|_.__/ \\___|_|")

	for i := 0; i < 25-len(versionString); i++ {
		print(" ")
	}

	println(versionString)

	http.Initialize()
}
