# n8n Development Environment - Daily Commands

## Quick Reference

```bash
# Stop for the day
docker compose -f docker-compose.dev.yml --profile dev down

# Start tomorrow
docker compose -f docker-compose.dev.yml --profile dev up -d

# View real-time logs
docker compose -f docker-compose.dev.yml logs -f

## Access Services

- [n8n Editor](http://localhost:5678)
- [ngrok Inspector](http://localhost:4040)
