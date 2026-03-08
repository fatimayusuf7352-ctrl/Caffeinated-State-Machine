## Overview
This PR introduces three core smart contracts that implement a caffeinated state machine system for monitoring production environments through coffee culture metaphors.

## Changes

### New Contracts

**jitter-detector.clar** (252 lines)
- Monitors over-caffeination levels in production systems
- Tracks system jitter levels with 5-tier classification (normal, mild, moderate, severe, critical)
- Implements alert system with configurable thresholds
- Maintains historical data for all caffeine level changes
- Provides comprehensive read-only functions for querying system status

**decaf-fallback.clar** (347 lines)
- Implements graceful degradation patterns for service failures
- Manages service states: operational, degraded, fallback, critical, maintenance
- Tracks health scores with automatic calculation based on state and failover history
- Supports configurable fallback services with auto-switch capabilities
- Maintains recovery logs and service history for audit trails

**steam-wand-events.clar** (355 lines)
- High-pressure event stream management system
- Supports multiple event types: pressure spikes, temperature changes, flow rates, system alerts, maintenance
- Implements pub-sub pattern with subscriber management
- Rate limiting to prevent event flooding (configurable max events per block)
- Event indexing for efficient stream-based queries

## Technical Details

### Architecture
- **No cross-contract calls**: Each contract operates independently
- **Owner-based access control**: Administrative functions restricted to contract owner
- **Comprehensive error handling**: Detailed error codes (u100-u309 range)
- **State validation**: All state transitions validated before execution

### Data Structures
- Uses maps for efficient key-value storage
- Tuples for complex data structures
- Counters for tracking global state
- Historical logging for audit capabilities

### Key Features
1. **Jitter Detection**
   - Real-time caffeine level monitoring (0-100 scale)
   - Automatic jitter level calculation
   - Alert generation when thresholds exceeded
   - Per-system configurable thresholds

2. **Fallback Management**
   - Priority-based service registry (low, medium, high, critical)
   - Health score calculation with penalty for repeated failures
   - Automatic failover tracking
   - Recovery time measurements

3. **Event Streaming**
   - Pressure-level based event categorization
   - Stream statistics (max pressure, average pressure)
   - Subscriber count tracking
   - Event indexing for historical queries

## Testing
All contracts pass `clarinet check` with:
- ✅ Valid Clarity syntax
- ✅ Type checking complete
- ⚠️ 33 warnings (unchecked data - expected for prototype)

## Contract Statistics
- **Total lines**: 954 lines of Clarity code
- **Public functions**: 24 across all contracts
- **Read-only functions**: 27 query functions
- **Data maps**: 12 persistent storage structures
- **Error codes**: 23 unique error types

## Use Cases
1. **Production monitoring**: Track system health through caffeine metaphors
2. **Incident response**: Automated fallback activation during failures
3. **Event-driven architecture**: Real-time state change notifications
4. **Audit trails**: Historical logging of all state transitions

## Breaking Changes
None - this is the initial implementation.

## Migration Notes
No migration required for initial deployment.

## Future Enhancements
- Cross-contract integration for coordinated state management
- Advanced filtering for event streams
- Time-series analytics for jitter trends
- Automated recovery procedures based on patterns

---

**Co-Authored-By**: Oz <oz-agent@warp.dev>
