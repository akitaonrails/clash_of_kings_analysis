-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-24 16:55:35

--[[
    描述:物品按scrollview 方式排列显示
]]

local multiRewardScroll = class("multiRewardScroll",cc.Node)
utils.multiRewardScroll = multiRewardScroll

function multiRewardScroll:ctor( viewSize,rewardInfo,ui_cfg,split_num,delta_y )
    split_num = split_num or 4
    delta_y = delta_y or 10

    local viewSize_W,i_res,i_size,dx,ts,label_cfg,st_y = unpack(ui_cfg)

    local res = table.mergeToGroup(rewardInfo,split_num)

    local strip_h = 4
    local row_num = #res
	local contentSize = cc.size( viewSize.width,math.max(viewSize.height,i_size * row_num + (row_num - 1) * delta_y + 2 * strip_h + st_y))

    local tn = cc.ScrollView:create()
    tn:setViewSize(viewSize)
    tn:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    tn:setClippingToBounds(true)
    tn:setBounceable(true)
    tn:setContentSize(contentSize)
    -- tn:setPosition(cc.p(0,-viewSize.height))
    self:addChild(tn)

    local tx = (viewSize.width - viewSize_W)/2

    local sy = contentSize.height - strip_h -st_y
    for i,v in ipairs(res) do
        local tr = utils.getMultiRewardNode( v,ui_cfg )
        tr:setPosition(cc.p(tx,sy - (i-1) * (i_size + delta_y) - i_size ))
        tr:setBounceable(false)
        tn:addChild(tr)
    end

end


return multiRewardScroll