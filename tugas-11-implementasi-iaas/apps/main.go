// Simulasi aplikasi / landing page klien PT Rvintech Digital Indonesia.
// Setiap instance menyajikan landing page + /health untuk health check.
package main

import (
	"fmt"
	"log"
	"os"

	"github.com/gofiber/fiber/v2"
)

func main() {
	if len(os.Args) < 3 {
		log.Fatal("Usage: rvintech-app <port> <client-name>")
	}
	port := os.Args[1]
	clientName := os.Args[2]

	app := fiber.New(fiber.Config{DisableStartupMessage: true})

	// Landing page
	app.Get("/", func(c *fiber.Ctx) error {
		html := fmt.Sprintf(`<!DOCTYPE html>
<html><head><title>%s</title></head>
<body style="font-family: sans-serif; max-width: 640px; margin: 4rem auto;">
  <h1>%s</h1>
  <p>Status: <strong style="color: green;">running</strong></p>
  <p>Aplikasi dikelola oleh <strong>PT Rvintech Digital Indonesia</strong>.</p>
</body></html>`, clientName, clientName)
		return c.Type("html").SendString(html)
	})

	// Health endpoint
	app.Get("/health", func(c *fiber.Ctx) error {
		return c.JSON(fiber.Map{
			"status": "ok",
			"client": clientName,
			"port":   port,
		})
	})

	// Hello API
	app.Get("/api/hello", func(c *fiber.Ctx) error {
		return c.JSON(fiber.Map{
			"message": "Hello from " + clientName,
			"service": "rvintech-custom-vm",
		})
	})

	log.Printf("[%s] listening on :%s", clientName, port)
	log.Fatal(app.Listen("0.0.0.0:" + port))
}