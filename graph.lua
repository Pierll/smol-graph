math.randomseed(os.time())

local Graph = {}

Graph.ENABLE_LOG = true

--remove the first element n from array t (by searching it)
local array_remove = function(t, n)
  for i = 1, #t do
    if t[i] == n then
      table.remove(t, i)
      break
    end
  end
end

-- returns a simple shallow copy
local array_copy = function(t)
  local newtable = {}
  for i = 1, #t do
    newtable[i] = t[i]
  end

  return newtable
end

local log = function(t)
  if Graph.ENABLE_LOG then
    print(t)
  end
end

-- represent a node, attr is the attributes of the node, _n_out are the successors ids of the node and _n_in the predecessors ids
local Node = {}
Node.new = function(id, attr, _n_out, _n_in)
  local self = {}
  
  self.id = id
  
  if attr == nil then
    attr = {}
  end
  
  self.attr = attr
  self._n_out = _n_out
  self._n_in = _n_in

  self.remove_edge = function(e)
    array_remove(self._n_out, e)
    array_remove(self._n_in, e)
  end
  
  return self
end


--represent an edge
local Edge = {}
Edge.new = function(eid, attr, src, dst)
  local self = {}
  self.eid = eid

  if attr == nil then
    attr = {}
  end
  self.attr = attr
  self.src = src
  self.dst = dst
  
  return self
end

--[[
  The node number and allow_self_loop are optionnals
--]]
Graph.new = function(node_number, allow_self_loop, allow_multi_edges)
  local self = {}
  -- map node id -> true if node exists
  local _nodes = {}

  -- map node id -> incoming edges 
  local _nodes_in = {}
  -- map node id -> outgoing edges 
  local _nodes_out = {}
  -- map node id -> table of node attributes
  local _nodes_attr = {}
  
  -- map edge id -> edge
  local _edges = {}

  -- PRIVATE FUNCTIONS
  local id_gen_node = 0
  local id_gen_edge = 0
  local internal_id_gen = 0

  function gen_edge_id()
    id_gen_edge = id_gen_edge+ 1
    return id_gen_edge
  end

  -- generate an id using an incrementing variable
  function gen_node_id()
    id_gen_node = id_gen_node + 1
    local id = id_gen_node
    return id
  end

  function gen_internal_id()
    internal_id_gen = internal_id_gen + 1
    return internal_id_gen
  end

  function valid_node(nid)
    if _nodes[nid] == nil then
      --print("the node " .. nid .." does not exist")
      return false
    end
    return true
  end
  
  -- PUBLIC FUNCTIONS

  --[[ Return node object for Node id

      return: node object or nil in case of error ]]
  function self.node(nid)
    if not valid_node(nid) then return nil end
    
    -- todo return copy instead
    return Node.new(nid, _nodes_attr[nid], _nodes_out[nid], _nodes_in[nid])
  end

  --[[ Return edge object for edge id

      return: edge object or nil in case of error ]]
  function self.edge(eid)
    if edges[eid] == nil then return nil end
    local e = _edges[eid]

    return Edge.new(eid, array_copy(e.attr), e.src, e.dst)
  
  end

  --[[ Return how many nodes are in the graph ]]
  function self.nodecount()
    return #_nodes
  end

  --[[ Return a list of all node ids ]]
  function self.all_nodes()
    local nids = {}
    for k, _ in pairs(_nodes) do
      nids[#nids+1] = k
    end

    return nids
  end

  --[[ Return a list of all edge ids ]]
  function self.all_edges()
    local eids = {}
    for k, _ in pairs(_edges) do
      eids[#eids+1] = k
    end

    return eids
  end

  --[[ Return how many edges are in the graph ]]
  function self.edgecount()
    return #_edges
  end

  --[[ add a single node in the graph
  
    attr: the attributes of the node (optionnal) 
    
    return: node id ]]
  function self.add_node(attr)
    id = gen_node_id()
    _nodes[id] = true
    _nodes_attr[id] = attr

    return id
  end

  --[[ add n nodes to the graph ]]
  function self.add_nodes(n)
    for i=1, n do
      _, id = self.add_node()
    end
  end

  --[[ delete a node and its edges 
  
      nid: the node id 
      
      return: true is successfull, false otherwise ]]
      
  function self.delete_node(nid)
    if not valid_node(nid) then 
      log("Cannot delete: node id is invalid")
      return false 
    end
    
    -- first remove the edges connected to this node
    local edges_del = {}
    --remove the edges from other src/dst
    for _, edge_id in pairs(_nodes_out[nid]) do
      array_remove(_nodes_in[_edges[edge_id].dst], edge_id)
      table.insert(edges_del, edge_id)
    end
    for _, edge_id in pairs(_nodes_in[nid]) do
      array_remove(_nodes_out[_edges[edge_id].dst], edge_id)
      table.insert(edges_del, edge_id)
    end

    --now remove the edges themselves
    for _, edge_id in pairs(edges_del) do 
      _edges[edge_id] = nil
    end

    --finally remove the node
    _nodes[nid] = nil
    _nodes_in[nid] = nil
    _nodes_out[nid] = nil

    return true
  end

  --[[ add an edge between two nodes, attributes can be added to the edge (optionnal)
    nid1: the first node id (source)
    nid2: the second node id (dest)
    attr : optionnal, list of attributes 
    
    return edge eid or nil in case of error ]]
  function self.connect(nid1, nid2, attr)
    if not valid_node(nid1) then return nil end
    if not valid_node(nid2) then return nil end
    -- init nodes out/in table if not used
    if _nodes_in[nid1] == nil then _nodes_in[nid1] = {} end
    if _nodes_out[nid1] == nil then _nodes_out[nid1] = {} end
    if _nodes_in[nid2] == nil then _nodes_in[nid2] = {} end
    if _nodes_out[nid2] == nil then _nodes_out[nid2] = {} end
  
    local edges = self.get_edges(nid1, nid2)

    if (not allow_self_loop) and (nid1 == nid2) then
      print("Error this graph cannot do self loop")
      return nil
    end

    if (not allow_multi_edges) and (#edges >= 1) then
      print("Error this graph cannot have multiple edges")
      return nil
    end

    local eid = gen_internal_id()
    _edges[eid] = Edge.new(eid, attr, nid1, nid2)
    table.insert(_nodes_out[nid1], eid)
    table.insert(_nodes_in[nid2], eid)

    return eid
  end
  
  --[[ remove an edge between two nodes
    If the graph allow multiple edges, n can be provided to remove the n edge (start from 1).
    If there is multiple edges and n is not provided then the last edge is removed 

    nid1: the first node id (source)
    nid2: the second node id (dest)
    n: the edge position (optionnal)
    
    return true if successfull, false othewise ]]
  function self.disconnect(nid1, nid2, n)  
    if not valid_node(nid1) then return false end
    if not valid_node(nid2) then return false end
  
    local edges = self.get_edges(nid1, nid2) --TODO make internal get_edges without check and use it instead for speed
    
    if n == nil then
      n = #edges
    end
    if n > #edges then
      print("cannot delete this edge")
      return false
    end

    self.delete_edge(edges[n].eid)
    return true
    
  end

  --[[ remove all edges from the graph ]]
  function self.disconnect_all()
    for eid, _ in pairs(_edges) do
      self.delete_edge(eid)
    end
  end

  --[[
    Delete a specific edge by its id
    
    eid: edge id

    return true if successfull, false othewise ]]
  function self.delete_edge(eid)
    if _edges[eid] == nil then
      error("this edge does not exist")
      return false
    end
    local edge = _edges[eid]

    array_remove(_nodes_out[edge.src], eid)
    array_remove(_nodes_in[edge.dst], eid)
    _edges[eid] = nil

    return true
  end

   --[[ return true if node id is present in the graph, false otherwise ]]
  function self.node_exist(nid)
    return _nodes[nid] ~= nil
  end
  
  -- [[ return the first edge between two node, or nil if there are none ]]
  function self.get_edge(nid1, nid2)
    if not valid_node(nid1) then return nil end
    if not valid_node(nid2) then return nil end
    local edges = self.get_edges(nid1, nid2)
    if #edges == 0 then
      return nil
    end
    return edges[1]
  end

  --[[ return a list of directed edges between two nodes (from n1 to n2) 
    if multiple edges support is not enabled, the list size will always be 1 --]]
  function self.get_edges(nid1, nid2)
    if not valid_node(nid1) then return nil end
    if not valid_node(nid2) then return nil end
    if _nodes_out[nid1] == nil or _nodes_out[nid2] == nil then return nil end
    
    local insert = table.insert
    local edges = {}
    for _, id_edge in pairs(_nodes_out[nid1]) do
      if (_edges[id_edge].dst == nid2) then
        insert(edges, _edges[id_edge])
      end
    end

    return edges
  end

  --[[ return all edges between two nodes regardless of the direction (undirected) ]]
  function self.get_edges_undirected(nid1, nid2)
    if not valid_node(nid1) then return nil end
    if not valid_node(nid2) then return nil end
    
    local edges = {}
    local edges_in = self.get_edges(nid1, nid2)
    local edges_out = self.get_edges(nid2, nid1)
    for i = 1, #edges_in do table.insert(edges, edges_in[i]) end
    for i = 1, #edges_out do table.insert(edges, edges_out[i]) end
    return edges
  end

  --[[ return the neighbors ids for a node
   if mode is NEIGHBORS_IN, it returns the predecessors of the node, 
   if it's MODE_OUT it returns the sucessors
   if it's MODE_ALL it returns all connected nodes ]]
  function self.neighbors(nid, mode)
    if not valid_node(nid) then return nil end
    
    local neighbors_set = {}
    local edges = {}
    local out = _nodes_out[nid] or {}
    local ins = _nodes_in[nid] or {}
    
    if mode == Graph.NEIGHBORS_OUT then
      edges = array_copy(out)
    elseif mode == Graph.NEIGHBORS_IN then
      edges = array_copy(ins)
    elseif mode == Graph.NEIGHBORS_ALL then
      for i = 1, #ins do table.insert(edges, ins[i]) end
      for i = 1, #out do table.insert(edges, out[i]) end
    else
      log("neighbors mode is incorrect")
      return nil
    end
    return edges
  end

  function self.debug_print() 
    for nid, node in pairs(_nodes) do
      print("----- node : " .. nid)
      if #_nodes_in[nid] > 0 then print("\n#  edge in:") end
      for _, eid in pairs(_nodes_in[nid]) do
        print("  eid=" .. eid)
      end
      if #_nodes_out[nid] > 0 then print("\n#  edge out:") end
      for _, eid in pairs(_nodes_out[nid]) do
        print("  eid=" .. eid)
      end
    end
  end

  -- CONSTRUCTOR
  if (node_number == nil) then
    node_number = 0
  end

  if (allow_self_loop == nil) then
    allow_self_loop = true
  end
  
  local allow_self_loop = allow_self_loop

  if allow_multi_edges == nil then
    allow_multi_edges = true
  end
  
  if node_number > 0 then 
    for i = 1, node_number do
      self.add_node()
    end
  end
  
  return self
end

--enumerations
Graph.NEIGHBORS_IN = 1
Graph.NEIGHBORS_OUT = 2
Graph.NEIGHBORS_ALL = 3

return Graph
