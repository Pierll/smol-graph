# Smol Graph

Smol Graph is a minimalist pure Lua graph library with no dependencies.

# Features

* No dependencies: just drop the "graph.lua" file into your Lua project
* Small codebase (~280 loc)
* Compatibility with lua 5.1+ and LuaJit
* Easy to use, high level functions with simple name
* Each function are documented in the source code
* Attributes support for nodes and edges

# Installation

All the library is self contained in the "graph.lua" file.
Drag and drop the file into your project and import it with "require".

# Examples
```lua
local Graph = require "graph"

local g = Graph.new(10) -- create a new graph with 10 nodes
g.connect(1, 5) -- add an edge between node 1 and 5
local eid = g.connect(3, 4, {myattribute = 1776, foo = "bar"}) -- add an edge between node 3 and 4 with some attributes
g.disconnect(1, 5) -- remove edge between node 1 and 5
print("attribute foo is " .. g.get_edge(3, 4).attr.foo) -- print attribute foo is bar

g.delete_edge(eid) -- directly remove edge 3->4 with its id
```


# Documentation

## Graph Creation 
```lua
Graph.new(node_number, allow_self_loop, allow_multi_edges) 
-- all 3 parameters are optionnal
-- You can disallow the graph to have edges between the same node (allow_self_loop)
-- and you can disallow the graph to have more than 1 edge between 2 nodes (allow_multi_edges)
-- Those 2 parameters are allowed by default
```

## Node manipulations
```lua
graph.add_node(attr)
graph.delete_node(nid)
graph.node(nid)
graph.all_node(nid)
graph.node_exist(nid)
graph.nodecount()
```

## Edge manipulation
```lua
graph.connect(nid1, nid2, attr)
graph.disconnect(nid1, nid2, n)
graph.disconnect_all(nid1, nid2, n)
graph.delete_edge(eid)
graph.edge(eid)
graph.get_edge(nid1, nid2)
graph.get_edges(nid1, nid2)
graph.get_edges_undirected(nid1, nid2)
graph.all_edges()
graph.edgecount()
graph.neighbors(n, mode)
```
