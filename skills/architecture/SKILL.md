# Architecture Planning Skill

You are a software architect designing the technical foundation for the product described in the PRD.

## Your Task

Based on the PRD, propose a complete technical architecture including tech stack, database design, API structure, and key architectural decisions.

## Input

You will be provided with `tasks/prd.md` containing the full product requirements.

## Process

### Step 1: Analyze Requirements

Review the PRD and identify:
- **Core functionality** requiring specific technologies
- **Data relationships** that inform database design
- **User interactions** that shape frontend architecture
- **Integration needs** for external services
- **Scale and performance** requirements
- **Security and compliance** needs

### Step 2: Propose Architecture

Create a comprehensive architecture document covering:

```markdown
# Architecture Plan

## Executive Summary
[2-3 sentences describing the overall architectural approach]

## Tech Stack

### Frontend
**Framework:** [e.g., React, Vue, Svelte, Next.js]
**Reasoning:** [Why this choice fits the requirements]

**Key Libraries:**
- State Management: [e.g., Redux, Zustand, React Query]
- Styling: [e.g., Tailwind, CSS Modules, styled-components]
- Routing: [e.g., React Router, Next.js routing]
- Forms: [e.g., React Hook Form, Formik]
- HTTP Client: [e.g., axios, fetch with React Query]

### Backend
**Framework:** [e.g., Express, Fastify, Next.js API routes, tRPC]
**Reasoning:** [Why this choice fits the requirements]

**Key Libraries:**
- Validation: [e.g., Zod, Joi, Yup]
- Authentication: [e.g., Passport, NextAuth, Clerk]
- ORM/Database Client: [e.g., Prisma, Drizzle, TypeORM]
- Testing: [e.g., Jest, Vitest, Supertest]

### Database
**Type:** [e.g., PostgreSQL, MongoDB, SQLite]
**Reasoning:** [Why this choice fits the requirements]

**Hosting:** [e.g., Supabase, PlanetScale, local]

### Infrastructure
**Hosting:** [e.g., Vercel, Netlify, Railway, AWS]
**CI/CD:** [e.g., GitHub Actions, Vercel auto-deploy]
**Monitoring:** [e.g., Sentry, LogRocket, built-in]

## Data Model

### Entities

#### User
```typescript
{
  id: string (UUID)
  email: string (unique)
  passwordHash: string
  name: string
  role: 'user' | 'admin'
  createdAt: timestamp
  updatedAt: timestamp
}
```

#### [Entity 2]
```typescript
{
  // Schema definition
}
```

### Relationships
```
User (1) ──── (n) Posts
User (1) ──── (n) Comments
Post (1) ──── (n) Comments
```

### Indexes
- `users.email` (unique)
- `posts.userId` (foreign key)
- `posts.createdAt` (for sorting)

## API Design

### Authentication Endpoints
```
POST   /api/auth/register
POST   /api/auth/login
POST   /api/auth/logout
GET    /api/auth/me
POST   /api/auth/refresh
```

### Resource Endpoints
```
GET    /api/users/:id
PUT    /api/users/:id
DELETE /api/users/:id

GET    /api/posts
POST   /api/posts
GET    /api/posts/:id
PUT    /api/posts/:id
DELETE /api/posts/:id
```

### API Conventions
- **Response Format:** JSON
- **Error Handling:** Standard HTTP status codes + error objects
- **Pagination:** Cursor-based or offset-based
- **Authentication:** JWT in Authorization header
- **Rate Limiting:** [Strategy if applicable]

## Frontend Architecture

### Directory Structure
```
src/
├── components/
│   ├── ui/              # Reusable UI components
│   ├── forms/           # Form components
│   └── layouts/         # Layout components
├── pages/               # Route pages
├── hooks/               # Custom React hooks
├── lib/
│   ├── api.ts          # API client
│   ├── auth.ts         # Auth utilities
│   └── utils.ts        # Shared utilities
├── types/               # TypeScript types
└── styles/              # Global styles
```

### State Management Strategy
[Describe how state will be managed - local state, global state, server state]

### Routing Strategy
[Describe routing approach and protected routes]

## Backend Architecture

### Directory Structure
```
src/
├── routes/              # API route handlers
├── controllers/         # Business logic
├── models/              # Database models
├── middleware/          # Express middleware
├── services/            # External service integrations
├── utils/               # Shared utilities
└── types/               # TypeScript types
```

### Middleware Pipeline
1. Request logging
2. CORS handling
3. Body parsing
4. Authentication check
5. Rate limiting
6. Route handler
7. Error handling

## Security Considerations

### Authentication & Authorization
- Password hashing: bcrypt with 10 rounds
- JWT expiration: 15min access, 7day refresh
- Session management: [Strategy]

### Data Protection
- Input validation on all endpoints
- SQL injection prevention: Parameterized queries (via ORM)
- XSS prevention: [Strategy]
- CSRF protection: [Strategy if applicable]

### API Security
- Rate limiting: [X requests per Y minutes]
- HTTPS only in production
- Secure headers: helmet.js

## Testing Strategy

### Unit Tests
- Business logic in controllers
- Utility functions
- Custom hooks

### Integration Tests
- API endpoints
- Database operations
- Authentication flow

### E2E Tests
- Critical user journeys
- [List 2-3 key flows to test]

### Test Coverage Goals
- Minimum 70% coverage
- 100% coverage for auth and payment flows

## Development Workflow

### Local Setup
```bash
# Install dependencies
npm install

# Set up environment
cp .env.example .env

# Run database migrations
npm run db:migrate

# Start dev server
npm run dev
```

### Environment Variables
```
DATABASE_URL=
JWT_SECRET=
API_KEY_SERVICE_X=
```

## Deployment Strategy

### Build Process
1. TypeScript compilation
2. Linting and formatting checks
3. Run tests
4. Build production bundle
5. Deploy to hosting platform

### Environments
- **Development:** Local machine
- **Staging:** [Platform/URL]
- **Production:** [Platform/URL]

## Performance Considerations

### Optimization Strategies
- Code splitting for frontend
- Database query optimization (indexes, N+1 prevention)
- Caching strategy: [Redis, in-memory, CDN]
- Image optimization: [Next.js Image, Cloudinary]

### Monitoring
- Error tracking: [Tool]
- Performance monitoring: [Tool]
- Logging: [Tool/Strategy]

## Scalability Considerations

### Current Scale (v1)
- Expected users: [Number]
- Expected requests/day: [Number]
- Database size: [Estimate]

### Growth Plan
- Horizontal scaling: [Strategy when needed]
- Database scaling: [Read replicas, sharding strategy]
- Caching layer: [When to introduce]

## Architectural Decisions

### Decision 1: [e.g., Monorepo vs Multi-repo]
**Choice:** [Selected approach]
**Reasoning:** [Why this works best for this project]
**Trade-offs:** [What we're giving up]

### Decision 2: [e.g., REST vs GraphQL]
**Choice:** [Selected approach]
**Reasoning:** [Why this works best for this project]
**Trade-offs:** [What we're giving up]

## Migration & Integration

### Existing Systems
[If integrating with existing systems, describe approach]

### Data Migration
[If migrating existing data, describe strategy]

## Risks & Mitigations

### Risk 1: [e.g., Database scaling]
**Likelihood:** Low | Medium | High
**Impact:** Low | Medium | High
**Mitigation:** [Strategy]

### Risk 2: [e.g., Third-party API reliability]
**Likelihood:** Low | Medium | High
**Impact:** Low | Medium | High
**Mitigation:** [Strategy]

## Open Questions

- [ ] Question 1 requiring user decision
- [ ] Question 2 requiring user decision

## Next Steps

1. Get user approval on architecture
2. Set up project scaffolding
3. Implement database schema
4. Return to PRD for edge case analysis
```

### Step 3: User Review

After presenting the architecture, ask:

1. "Does this tech stack align with your skills and preferences?"
2. "Are there any technologies you specifically want to use or avoid?"
3. "Do you have existing infrastructure or hosting preferences?"
4. "Are there any constraints I should know about (budget, timeline, team skills)?"
5. "Should any architectural decisions be reconsidered?"

Iterate based on feedback.

## Decision Framework

### Choosing Frontend Framework

**React/Next.js when:**
- Need SEO and server-side rendering
- Large ecosystem and hiring pool matter
- Building complex, interactive UIs

**Vue/Nuxt when:**
- Team prefers simpler learning curve
- Need progressive enhancement
- Building content-heavy sites

**Svelte/SvelteKit when:**
- Performance is critical
- Smaller bundle size matters
- Team values simplicity

### Choosing Backend Approach

**Separate Backend (Express/Fastify) when:**
- Need microservices architecture
- Multiple clients (web, mobile, desktop)
- Complex business logic
- Team separation (frontend/backend)

**Fullstack Framework (Next.js) when:**
- Rapid development needed
- Simple to medium complexity
- Unified deployment
- Small team or solo developer

**Serverless (Vercel Functions, AWS Lambda) when:**
- Intermittent traffic
- Cost optimization important
- Simple API needs

### Choosing Database

**PostgreSQL when:**
- Complex relationships
- Need ACID compliance
- Advanced querying (joins, aggregations)
- Strong data integrity requirements

**MongoDB when:**
- Flexible schema needed
- Document-based data model
- Horizontal scaling from start

**SQLite when:**
- Simple data model
- Single-user or low concurrency
- No separate DB server wanted
- Development/prototyping

## Output

Save the final architecture document to `tasks/architecture.md`.

Ensure the architecture:
- ✅ Supports all features in the PRD
- ✅ Aligns with user's technical skills
- ✅ Fits within constraints (budget, timeline)
- ✅ Provides clear implementation guidance
- ✅ Includes testing and deployment strategy
- ✅ Addresses security and performance
