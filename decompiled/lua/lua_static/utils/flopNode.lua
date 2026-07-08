-- @Author: tangwen
-- @Desc:   翻面结点 类
-- @Note:   node_arr 长度为2

local flopNode = class("flopNode")
utils.flopNode = flopNode

function flopNode:ctor( node_arr,flopTime )
    assert(#node_arr == 2,'node_arr must have 2 node')
    self.m_node_arr = node_arr
    self.m_flopTime = flopTime or 1

    self.m_flopActTag = 1
end

function flopNode:setShow( idx )
    if self.m_curShow == idx then
        return
    end

    self.m_curShow = idx
    for i,v in ipairs(self.m_node_arr) do
        v:setVisible( idx == i )
    end
end

function flopNode:animateFlop( call_back )
    local curShowIdx = self.m_curShow
    local nextShowIdx = curShowIdx == 1 and 2 or 1
    
    local curNode = self.m_node_arr[curShowIdx]
    local nextNode = self.m_node_arr[nextShowIdx]

    self:tryCleanAct()

    local tact = cc.Sequence:create(cc.ScaleTo:create(self.m_flopTime,0,curNode:getScaleY(  )),
        cc.Hide:create() )
    tact:setTag(self.m_flopActTag)
    curNode:runAction(tact)

    nextNode:setScaleX( 0 )
    local tact = cc.Sequence:create(cc.DelayTime:create(self.m_flopTime),cc.Show:create(),cc.ScaleTo:create(self.m_flopTime,1,nextNode:getScaleY(  )),
        cc.CallFunc:create(call_back or function (  )
    end) )
    tact:setTag(self.m_flopActTag)
    nextNode:runAction(tact)

    self.m_curShow = nextShowIdx
end

function flopNode:tryCleanAct(  )
    for _,v in ipairs(self.m_node_arr) do
        v:stopActionByTag(self.m_flopActTag)
        v:setScaleX( 1 )
    end
end

return flopNode