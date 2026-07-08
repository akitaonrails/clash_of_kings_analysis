-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-01-16 21:32:01

--[[
    描述:弹出结点 可设置四个方向
]]

local jumpOutNode = class("jumpOutNode",cc.Node)
utils.jumpOutNode = jumpOutNode

local Direction = utils.toNumberEnum({
    {"Top2Down",1}, --从上往下弹
    {"Down2Top"}, --从下往上弹
    {"Left2Right"}, --从左往右弹
    {"Right2Left"}, --从右往左弹
})

local Direction2Anchor = {
    [Direction.Top2Down] = cc.p(0.5,1),
    [Direction.Down2Top] = cc.p(0.5,0),
    [Direction.Left2Right] = cc.p(0,0.5),
    [Direction.Right2Left] = cc.p(1,0.5),
}

function jumpOutNode.getDirectionIndex(  )
    return Direction
end

function jumpOutNode:getScrollView( w,h,anchor,v_or_h )
    local viewSize = cc.size(w,h)

    local tn = cc.ScrollView:create()
    tn:setDirection(v_or_h)
    tn:setClippingToBounds(true)
    tn:setBounceable(true)

    tn:setViewSize(viewSize)
    tn:setContentSize(viewSize)
    tn:setAnchorPoint( anchor )
    return tn
end

function jumpOutNode:ctor( creators,direction,unit_size,maxLength,act_from_to )
    creators = creators or {}
    direction = direction or Direction.Top2Down
    unit_size = unit_size or cc.size(90,90)
    maxLength = maxLength or 3
    act_from_to = act_from_to or {0,3}

    self.m_unit_size = unit_size
    self.m_maxLength = maxLength
    self.m_direction = direction
    self.m_isVertical = direction == Direction.Top2Down or direction == Direction.Down2Top
    self.m_incDir = self.m_isVertical and 'height' or 'width'
    local dir_big2small = self.m_direction == Direction.Top2Down or self.m_direction == Direction.Right2Left
    self.m_dir_big2small = dir_big2small
    self.m_act_from_to = act_from_to
    self.m_to_pos = cc.p(0,0)
    self.m_nodesArr = {}

    -- untouch btn
    local btn = utils.makeControlBtn( {nil,cc.size(unit_size.width,unit_size.height * 2)} )
    btn:setAnchorPoint( Direction2Anchor[direction] )
    btn:setZoomOnTouchDown(false)
    self:addChild(btn,-1)
    self.m_untouchBtn = btn

    -- clipNode
    local clipNode = CCClipNode:call("create", unit_size.width, unit_size.height )
    clipNode = tolua.cast(clipNode, "cc.Node")
    self:addChild(clipNode)
    self.m_clipNode = clipNode
    clipNode:setAnchorPoint( Direction2Anchor[direction] )

    -- scrollview
    local tn = self:getScrollView(65 ,unit_size.height , Direction2Anchor[direction],
        self.m_isVertical and cc.SCROLLVIEW_DIRECTION_VERTICAL or cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    clipNode:addChild(tn)
    tn:setPosition( cc.p(0,0) )
    self.m_srollNode = tn

    -- function arr to create content node
    for _,v in ipairs(creators) do
        local tn = v and v()
        if tn then
            self:addNode(tn)
        end
    end
end

function jumpOutNode:_findNode( tn )
    local key = table.findVar( self.m_nodesArr, tn )
    if key then
        return tn,key
    else
        return nil,nil
    end
end

function jumpOutNode:_adjustClipSize(  )
    local now_nodes_num = #self.m_nodesArr
    local dyn_dir = self.m_incDir
    local dyn_is_height = self.m_incDir == 'height'
    local fix_dir = dyn_is_height and 'width' or 'height'

    local dyn_num = math.min(now_nodes_num,self.m_maxLength)
    local adj_view = false

    if self.m_preve_view_num ~= dyn_num then
        self.m_preve_view_num = dyn_num
        adj_view = true

        local t_size = dyn_is_height and cc.size(self.m_unit_size[fix_dir],self.m_unit_size[self.m_incDir] * dyn_num) or
        cc.size(self.m_unit_size[self.m_incDir] * dyn_num,self.m_unit_size[fix_dir])

        self.m_clipNode:setContentSize( t_size )
        self.m_srollNode:setViewSize( t_size )
        self.m_untouchBtn:setPreferredSize( t_size )
        if self.m_isDebug then
            utils.showALayout( self.m_clipNode, t_size )
        end
    end

    if self.m_preve_real_num ~= now_nodes_num then
        self.m_preve_real_num = now_nodes_num

        local dyn_len = self.m_unit_size[self.m_incDir] * now_nodes_num
        local t_size = dyn_is_height and cc.size(self.m_unit_size[fix_dir],dyn_len) or
        cc.size(dyn_len,self.m_unit_size[fix_dir])

        self.m_srollNode:setContentSize( t_size )

        local dir_big2small = self.m_dir_big2small
        local dir_isVert = self.m_direction == Direction.Top2Down or self.m_direction == Direction.Down2Top
        local startValue = dir_big2small and dyn_len or 0
        local sig = dir_big2small and -1 or 1
        local setFunc = dir_isVert and 'setPositionY' or 'setPositionX'
        local otherSetFunc = dir_isVert and 'setPositionX' or 'setPositionY'
        local use_edge = dir_isVert and self.m_unit_size.height or self.m_unit_size.width
        local other_edge_1 = dir_isVert and self.m_unit_size.width or self.m_unit_size.height
        local other_edge_2 = dir_isVert and 'width' or 'height'

        for i,v in ipairs(self.m_nodesArr) do
            -- v[setFunc](v,startValue + sig * (0.5 + (i-1)) * use_edge )
            v[setFunc](v,startValue + sig * (dir_big2small and i or (i-1)) * use_edge )
            v[otherSetFunc](v,(other_edge_1 - v:getContentSize(  )[other_edge_2] ) / 2)
        end

        if dir_big2small then
            local inner_cter = self.m_srollNode:getChildren(  )[1]
            inner_cter[setFunc](inner_cter ,(self.m_preve_view_num - self.m_preve_real_num) * self.m_unit_size[self.m_incDir])
        end

        if adj_view then
            local view_len = self.m_preve_view_num * self.m_unit_size[self.m_incDir]
            self.m_from_pos = dir_isVert and cc.p(0,-1 * sig * view_len ) or cc.p(-1 * sig * view_len,0)
        end
    end
end

-- 如有自定义弹出效果可继承后复写改方法
function jumpOutNode:setShow( isShow,act_dt,finish_func )
    if self.m_inMoving then
        return
    end

    act_dt = act_dt or 1
    finish_func = finish_func or function (  )
        
    end
    self.m_inMoving = true
    local scrollNode = self.m_srollNode
    scrollNode:stopAllActions()
    if isShow then
        self:setVisible( true )
        scrollNode:setPosition( self.m_from_pos )
        scrollNode:runAction( cc.Sequence:create( cc.EaseSineIn:create(cc.MoveTo:create(act_dt,self.m_to_pos)),
            cc.CallFunc:create(function (  )
                self.m_inMoving = false
                if finish_func then
                    finish_func(true)
                end
            end )) )
    else
        scrollNode:setPosition( self.m_to_pos )
        scrollNode:runAction(cc.Sequence:create(cc.EaseSineIn:create(cc.MoveTo:create(act_dt,self.m_from_pos)),
            cc.CallFunc:create( function (  )
                self.m_inMoving = false
                if finish_func then
                    finish_func(false)
                end
                self:setVisible( false )
            end )))
    end
end

function jumpOutNode:addNode( tn )
    local findOne,findIdx = self:_findNode(tn)
    if not findOne then
        table.insert(self.m_nodesArr,tn)
        self.m_srollNode:addChild(tn)
        self:_adjustClipSize()
    end
end

function jumpOutNode:removeNode( tn )
    local findOne,findIdx = self:_findNode(tn)
    if findOne then
        table.remove(self.m_nodesArr,findIdx)
        tn:removeFromParentAndCleanup( true )
        self:_adjustClipSize()
    end
end

function jumpOutNode:getNodesArr(  )
    return self.m_nodesArr or {}
end

function jumpOutNode:isEmpty(  )
    return #self:getNodesArr() == 0
end

function jumpOutNode:isInMoving(  )
    return self.m_inMoving
end

function jumpOutNode:setDebugEnable( isDebug )
    self.m_isDebug = isDebug
end

return jumpOutNode