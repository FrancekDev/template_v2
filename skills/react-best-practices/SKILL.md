# React Best Practices Skill

## What is This?

This skill provides comprehensive React and Next.js best practices curated by Vercel, based on over 10 years of production experience. It contains 40+ optimization rules organized into 8 priority categories, designed to help you write performant, maintainable React code.

## When to Use This Skill

Use these guidelines when:

- Writing new React components or Next.js pages
- Implementing data fetching (client or server-side)
- Reviewing code for performance issues
- Refactoring existing React/Next.js code
- Optimizing bundle size or load times
- Building production-ready React applications

## Why These Practices Matter

React performance issues typically fall into these categories:

1. **Waterfalls** - Sequential data loading multiplies network latency (biggest impact)
2. **Bundle bloat** - Shipping unnecessary code slows initial load
3. **Unnecessary re-renders** - Wasted computation degrades responsiveness
4. **Server inefficiency** - Poor server-side patterns increase database load

Following these practices prevents common pitfalls and ensures your React applications perform well at scale.

## The 8 Priority Categories

### 1. Eliminating Waterfalls (CRITICAL)

Waterfalls are the #1 performance killer. Each sequential `await` adds full network latency.

#### Pattern: Defer Await Until Needed

Move `await` into conditional branches to avoid fetching data that may not be used.

```typescript
// ❌ Blocks regardless of condition
async function handleRequest(userId: string, skipProcessing: boolean) {
  const userData = await fetchUserData(userId);
  if (skipProcessing) return { skipped: true };
  return processUserData(userData);
}

// ✅ Only fetches when needed
async function handleRequest(userId: string, skipProcessing: boolean) {
  if (skipProcessing) return { skipped: true };
  const userData = await fetchUserData(userId);
  return processUserData(userData);
}
```

#### Pattern: Promise.all() for Independent Operations

Parallelize unrelated async calls to reduce round trips.

```typescript
// ❌ Sequential: 3 network round trips
async function getData() {
  const user = await fetchUser();
  const posts = await fetchPosts();
  const comments = await fetchComments();
  return { user, posts, comments };
}

// ✅ Parallel: 1 round trip
async function getData() {
  const [user, posts, comments] = await Promise.all([
    fetchUser(),
    fetchPosts(),
    fetchComments(),
  ]);
  return { user, posts, comments };
}
```

#### Pattern: Handle Partial Dependencies

When some data depends on other data, start independent fetches immediately.

```typescript
// ❌ Everything waits for user
async function getData(userId: string) {
  const user = await fetchUser(userId);
  const posts = await fetchPosts(userId);
  const analytics = await fetchAnalytics();
  return { user, posts, analytics };
}

// ✅ Analytics starts immediately
async function getData(userId: string) {
  const analyticsPromise = fetchAnalytics();
  const user = await fetchUser(userId);
  const posts = await fetchPosts(userId);
  const analytics = await analyticsPromise;
  return { user, posts, analytics };
}
```

#### Pattern: Suspense Boundaries

Use React Suspense to allow components to fetch data in parallel.

```typescript
// ✅ All fetches start immediately
export default function Page() {
  return (
    <div>
      <Suspense fallback={<SidebarSkeleton />}>
        <Sidebar /> {/* fetches sidebar data */}
      </Suspense>
      <Suspense fallback={<ContentSkeleton />}>
        <MainContent /> {/* fetches main data */}
      </Suspense>
      <Suspense fallback={<FooterSkeleton />}>
        <Footer /> {/* fetches footer data */}
      </Suspense>
    </div>
  )
}
```

### 2. Bundle Size Optimization (CRITICAL)

Large bundles slow initial page load and increase parse time.

#### Pattern: Avoid Barrel File Imports

Direct imports enable tree-shaking and reduce bundle size.

```typescript
// ❌ Imports entire library tree (hundreds of components)
import { Button, Card, Modal } from "@ui/components";

// ✅ Only includes Button component
import Button from "@ui/components/Button";

// ✅ Alternative: named import from specific file
import { Button } from "@ui/components/Button";
```

#### Pattern: Dynamic Imports for Heavy Components

Lazy-load components only when needed to reduce initial bundle.

```typescript
// ❌ Always loads entire chart library upfront
import { Chart } from '@visx/visx'

export function Dashboard() {
  return <Chart data={data} />
}

// ✅ Loads chart library only on demand
import dynamic from 'next/dynamic'

const Chart = dynamic(() => import('@visx/visx').then(mod => mod.Chart), {
  loading: () => <Skeleton className="h-64" />,
  ssr: false // Skip server-side rendering if not needed
})

export function Dashboard() {
  return <Chart data={data} />
}
```

#### Pattern: Defer Third-Party Scripts

Load analytics, ads, and chat widgets after page content.

```typescript
// ✅ Next.js Script component with strategy
import Script from 'next/script'

export default function Layout({ children }) {
  return (
    <>
      {children}
      <Script
        src="https://analytics.example.com/script.js"
        strategy="lazyOnload" // Load after page is interactive
      />
    </>
  )
}
```

#### Pattern: Conditional Module Loading

Only import modules when specific features are used.

```typescript
// ❌ Always imports PDF library
import { generatePDF } from 'pdf-lib'

export function DocumentActions({ doc }) {
  async function handleExport() {
    const pdf = await generatePDF(doc)
    download(pdf)
  }
  return <button onClick={handleExport}>Export PDF</button>
}

// ✅ Imports PDF library only when exporting
export function DocumentActions({ doc }) {
  async function handleExport() {
    const { generatePDF } = await import('pdf-lib')
    const pdf = await generatePDF(doc)
    download(pdf)
  }
  return <button onClick={handleExport}>Export PDF</button>
}
```

### 3. Server-Side Performance (HIGH)

Efficient server-side patterns reduce database load and API latency.

#### Pattern: Per-Request Deduplication with React.cache()

Prevent duplicate database calls within a single request.

```typescript
import { cache } from "react";

// ❌ Multiple calls to same endpoint
async function getUser(userId: string) {
  return db.users.findUnique({ where: { id: userId } });
}

// Component A calls getUser('123')
// Component B calls getUser('123')
// Result: 2 database queries

// ✅ Deduplicated per request
const getUser = cache((userId: string) => {
  return db.users.findUnique({ where: { id: userId } });
});

// Component A calls getUser('123')
// Component B calls getUser('123')
// Result: 1 database query (same Promise returned)
```

#### Pattern: Parallel Data Fetching with Component Composition

Split data requirements across components so fetches happen concurrently.

```typescript
// ❌ Sequential fetching
export default async function Page() {
  const user = await fetchUser()
  const posts = await fetchPosts()
  const comments = await fetchComments()

  return (
    <div>
      <Sidebar user={user} />
      <MainContent posts={posts} />
      <Footer comments={comments} />
    </div>
  )
}

// ✅ Parallel fetching through composition
async function Sidebar() {
  const user = await fetchUser()
  return <div>{/* render sidebar */}</div>
}

async function MainContent() {
  const posts = await fetchPosts()
  return <div>{/* render content */}</div>
}

async function Footer() {
  const comments = await fetchComments()
  return <div>{/* render footer */}</div>
}

export default function Page() {
  return (
    <div>
      <Sidebar /> {/* All three start fetching immediately */}
      <MainContent />
      <Footer />
    </div>
  )
}
```

#### Pattern: Minimize Serialized Props

Only send necessary data to client components.

```typescript
// ❌ Sends entire user object (password hash, tokens, etc.)
export default async function Page() {
  const user = await fetchFullUser()
  return <ClientProfile user={user} />
}

// ✅ Only sends display data
export default async function Page() {
  const user = await fetchFullUser()
  const displayData = {
    name: user.name,
    avatar: user.avatar,
    bio: user.bio
  }
  return <ClientProfile user={displayData} />
}
```

### 4. Client-Side Data Fetching (MEDIUM-HIGH)

Optimize client-side patterns for better UX and performance.

#### Pattern: SWR for Automatic Deduplication

Use SWR to deduplicate requests and manage cache.

```typescript
import useSWR from 'swr'

// ✅ Multiple components share same request
function UserProfile({ userId }) {
  const { data, error, isLoading } = useSWR(
    `/api/users/${userId}`,
    fetcher,
    {
      revalidateOnFocus: false,
      dedupingInterval: 5000 // Dedupe for 5 seconds
    }
  )

  if (isLoading) return <Skeleton />
  if (error) return <Error />
  return <div>{data.name}</div>
}
```

#### Pattern: Passive Event Listeners

Improve scroll performance with passive listeners.

```typescript
// ❌ Blocks main thread
useEffect(() => {
  function handleScroll() {
    // Update state based on scroll
  }
  window.addEventListener("scroll", handleScroll);
  return () => window.removeEventListener("scroll", handleScroll);
}, []);

// ✅ Non-blocking scroll
useEffect(() => {
  function handleScroll() {
    // Update state based on scroll
  }
  window.addEventListener("scroll", handleScroll, { passive: true });
  return () => window.removeEventListener("scroll", handleScroll);
}, []);
```

### 5. Re-render Optimization (MEDIUM)

Prevent unnecessary component updates to keep UI responsive.

#### Pattern: Extract to Memoized Components

Prevent child re-renders when parent state changes.

```typescript
// ❌ ExpensiveList re-renders on every count change
function Parent() {
  const [count, setCount] = useState(0)
  const items = useMemo(() => generateItems(), [])

  return (
    <>
      <button onClick={() => setCount(c => c + 1)}>Count: {count}</button>
      <ExpensiveList items={items} />
    </>
  )
}

// ✅ Memoized component skips re-render
const MemoizedList = memo(ExpensiveList)

function Parent() {
  const [count, setCount] = useState(0)
  const items = useMemo(() => generateItems(), [])

  return (
    <>
      <button onClick={() => setCount(c => c + 1)}>Count: {count}</button>
      <MemoizedList items={items} />
    </>
  )
}
```

#### Pattern: useMemo for Expensive Calculations

Cache computed values to avoid recalculation on every render.

```typescript
// ❌ Recalculates on every render
function ProductList({ products, filter }) {
  const filtered = products
    .filter(p => p.category === filter)
    .sort((a, b) => b.price - a.price)

  return <div>{/* render filtered */}</div>
}

// ✅ Only recalculates when dependencies change
function ProductList({ products, filter }) {
  const filtered = useMemo(() => {
    return products
      .filter(p => p.category === filter)
      .sort((a, b) => b.price - a.price)
  }, [products, filter])

  return <div>{/* render filtered */}</div>
}
```

#### Pattern: Use Transitions for Non-Urgent Updates

Keep UI responsive by deferring low-priority updates.

```typescript
import { useTransition, useState } from 'react'

function SearchResults() {
  const [isPending, startTransition] = useTransition()
  const [query, setQuery] = useState('')
  const [results, setResults] = useState([])

  function handleChange(e: React.ChangeEvent<HTMLInputElement>) {
    // High priority: update input immediately
    setQuery(e.target.value)

    // Low priority: defer expensive search
    startTransition(() => {
      const filtered = expensiveSearch(e.target.value)
      setResults(filtered)
    })
  }

  return (
    <>
      <input value={query} onChange={handleChange} />
      {isPending && <Spinner />}
      <ResultsList results={results} />
    </>
  )
}
```

#### Pattern: Lazy State Initialization

Avoid expensive computations on every render.

```typescript
// ❌ Runs on every render
function Component({ config }) {
  const [data, setData] = useState(processConfig(config))
  return <div>{/* ... */}</div>
}

// ✅ Runs only once
function Component({ config }) {
  const [data, setData] = useState(() => processConfig(config))
  return <div>{/* ... */}</div>
}
```

### 6. Rendering Performance (MEDIUM)

Optimize how React renders components to the DOM.

#### Pattern: content-visibility for Long Lists

Use CSS content-visibility to skip rendering off-screen content.

```css
/* Improves rendering of long lists */
.list-item {
  content-visibility: auto;
  contain-intrinsic-size: 200px; /* Estimated height */
}
```

```typescript
function LongList({ items }) {
  return (
    <div>
      {items.map(item => (
        <div key={item.id} className="list-item">
          {/* Complex content */}
        </div>
      ))}
    </div>
  )
}
```

#### Pattern: Conditional Rendering Over display: none

Unmount components instead of hiding them to save memory.

```typescript
// ❌ Component mounted but hidden
function Modal({ isOpen, children }) {
  return (
    <div style={{ display: isOpen ? 'block' : 'none' }}>
      {children}
    </div>
  )
}

// ✅ Component only mounted when needed
function Modal({ isOpen, children }) {
  if (!isOpen) return null
  return <div>{children}</div>
}
```

### 7. JavaScript Performance (LOW-MEDIUM)

Optimize common JavaScript patterns.

#### Pattern: Cache Expensive Lookups

Store computed values to avoid repeated calculations.

```typescript
// ❌ Repeated lookups in loop
function processItems(items: Item[]) {
  for (const item of items) {
    const isActive = item.status.toLowerCase() === "active";
    if (isActive) {
      // process
    }
  }
}

// ✅ Cache repeated operations
function processItems(items: Item[]) {
  for (const item of items) {
    const status = item.status.toLowerCase();
    if (status === "active") {
      // process
    }
  }
}
```

#### Pattern: Use Set/Map for Fast Lookups

Replace array operations with O(1) lookups.

```typescript
// ❌ O(n) lookup for each item
const ids = ["id1", "id2", "id3"];
if (ids.includes(userId)) {
  // ...
}

// ✅ O(1) lookup
const idSet = new Set(["id1", "id2", "id3"]);
if (idSet.has(userId)) {
  // ...
}
```

### 8. Advanced Patterns (LOW)

Patterns for specific edge cases and advanced scenarios.

#### Pattern: useCallback for Stable References

Prevent child re-renders caused by new function references.

```typescript
// ❌ New function on every render
function Parent() {
  const handleClick = (id: string) => {
    console.log(id)
  }

  return <MemoizedChild onClick={handleClick} />
}

// ✅ Stable function reference
function Parent() {
  const handleClick = useCallback((id: string) => {
    console.log(id)
  }, [])

  return <MemoizedChild onClick={handleClick} />
}
```

## Integration with This Template

### During PRD Generation (Phase 2)

When using the React tech stack:

- User stories should reference these patterns when applicable
- Acceptance criteria should include performance considerations
- Example: "Implement user list with pagination and memoization"

### During Build Phase (Phase 6)

When building React features:

1. Apply waterfall elimination patterns to data fetching
2. Use dynamic imports for heavy components
3. Implement proper memoization for expensive operations
4. Follow server-side best practices for Next.js server components

### Quality Checks

React/Next.js projects should include:

- Bundle size analysis: `npm run build` and check output
- Lighthouse performance scores
- React DevTools Profiler for re-render analysis

## Installation (Optional)

The official Vercel skill can be installed via:

```bash
npx skills add @vercel/react-best-practices
```

Or reference this guide directly in your projects.

## Resources

- [Vercel React Best Practices Repository](https://github.com/vercel-labs/agent-skills/tree/main/skills/react-best-practices)
- [Vercel Blog: Introducing React Best Practices](https://vercel.com/blog/introducing-react-best-practices)
- [React Documentation](https://react.dev)
- [Next.js Documentation](https://nextjs.org/docs)

## Best Practices Summary

**Critical (Fix First)**:

1. Parallelize independent async operations with Promise.all()
2. Use direct imports instead of barrel files
3. Dynamic import heavy components
4. Defer awaits until actually needed

**High Priority**:

1. Use React.cache() for server-side deduplication
2. Minimize serialized props to client components
3. Implement Suspense boundaries for parallel loading

**Medium Priority**:

1. Memoize expensive components and calculations
2. Use transitions for non-urgent updates
3. Implement passive event listeners for scroll/touch

**Ongoing**:

1. Monitor bundle size with each build
2. Profile re-renders with React DevTools
3. Measure Core Web Vitals in production
4. Update practices as React evolves

## When NOT to Apply

- Premature optimization: Don't optimize until you measure a problem
- Over-memoization: memo() and useMemo() have overhead
- Simple components: Small, fast components don't need optimization
- Prototypes: Focus on functionality first, optimize later

## Common Pitfalls

1. **Over-parallelization**: Too many parallel requests can overwhelm servers
2. **Stale memoization**: Forgetting to include dependencies in dependency arrays
3. **Bundle splitting**: Too many dynamic imports increase request count
4. **Cache invalidation**: Not updating cached data when underlying data changes

## Conclusion

These patterns represent 10+ years of React production experience at Vercel. Prioritize eliminating waterfalls and reducing bundle size for the biggest performance wins. Apply other optimizations based on measured performance issues in your specific application.
