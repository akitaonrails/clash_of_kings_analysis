-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-07-04 21:22:06

--[[
    描述:复用节点池,注意release只是 隐藏
    对外接口: getFromPool purgeAll
]]

local nodePool = class("nodePool")
utils.nodePool = nodePool

-- 1. 传入了node(注意此node必须是一个独立的node) 宿主getFromPool 会addChild到宿主上, purgeAll会隐藏该宿主身上的所有node
-- 当node 销毁时自动销毁node 所有子node
-- 2. 未传入node 宿主getFromPool时自动 retain 当不用nodePool时 需要手动purgeAll 清除
function nodePool:ctor(node,create_func,set_func)

    self.m_node = node
    self.m_create_func = create_func
    self.m_set_func = set_func
    self.m_nowNodeArr = {}
    self.m_allNodeArr = {}
end

function nodePool:getFromPool( create_func )
    if not self.m_create_func and not create_func then
        return
    end

    local ts = table.remove(self.m_nowNodeArr)
    if not ts then
        local cf = self.m_create_func or create_func
        ts = cf()
        table.insert(self.m_allNodeArr,ts)
        if self.m_node then
            self.m_node:addChild(ts)
        else
            ts:retain()
        end
    else
        if self.m_set_func then
            self.m_set_func(ts)
        end
    end
    ts:setVisible(true)
    return ts
end

function nodePool:isEmpty(  )
    return table.isNilOrEmpty(self.m_allNodeArr)
end

function nodePool:_releaseToPool( ts )
    if not table.contains(self.m_nowNodeArr, ts) then
        table.insert(self.m_nowNodeArr, 1, ts)
    end
    
    ts:setVisible(false)
end

function nodePool:purgeAll(  )
    if not self.m_node then
        for _,v in ipairs(self.m_allNodeArr) do
            v:setVisible(false)
            v:release()
        end
        self.m_allNodeArr = {}
    else
        local ac = self.m_node:getChildren()
        for i=#ac,1,-1 do
            self:_releaseToPool(ac[i])
        end
    end
end

return nodePool