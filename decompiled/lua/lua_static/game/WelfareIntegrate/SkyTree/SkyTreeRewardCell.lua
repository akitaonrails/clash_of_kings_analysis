local SkyTreeRewardCell = class("SkyTreeRewardCell",
    function()
        return cc.Layer:create()
    end
)
SkyTreeRewardCell.__index = SkyTreeRewardCell

function SkyTreeRewardCell:create(type)
    local ret = SkyTreeRewardCell.new()
    if type == 1 then
        Drequire("game.WelfareIntegrate.SkyTree.SkyTreeRewardCell_ui"):create(ret)
    else
        Drequire("game.WelfareIntegrate.SkyTree.SkyTreeRewardCell2_ui"):create(ret)
    end
    return ret
end

function SkyTreeRewardCell:refreshCell(type, view, array, iconCellWidth, cellOffset, title)
    self.ui.m_lb:setString(getLang(title))   
    if type == 1 then
        local viewSize = self.ui.m_rewardList:getContentSize()
        local scrollView = cc.ScrollView:create()
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        scrollView:setClippingToBounds(true)
        scrollView:setBounceable(true)
        local c_w = #array * (iconCellWidth + cellOffset)
        scrollView:setViewSize(viewSize)
        scrollView:setContentSize(cc.size(c_w,viewSize.height))
        for i, reward in pairs(array) do
            local itemNode = view:createItemNode(reward)
            local x = cellOffset + iconCellWidth * 0.5 + (i-1) * (iconCellWidth + cellOffset)
            local y = viewSize.height * 0.5
            itemNode:setPosition(cc.p(x, y))
            scrollView:addChild(itemNode)
        end
        if c_w < viewSize.width then
            scrollView:setPositionX(viewSize.width/2 - c_w/2)
            scrollView:setTouchEnabled(false)
        end
        self.ui.m_rewardList:addChild(scrollView)
    else
        for i,v in ipairs(array) do
            self.ui["m_level"..i]:setString(getLang("500106", i))  
            local viewSize = self.ui["m_rewardList"..i]:getContentSize()
            local scrollView = cc.ScrollView:create()
            scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
            scrollView:setClippingToBounds(true)
            scrollView:setBounceable(true)
            local c_w = #v * (iconCellWidth + cellOffset)
            scrollView:setViewSize(viewSize)
            scrollView:setContentSize(cc.size(c_w,viewSize.height))
            for i, reward in pairs(v) do
                local itemNode = view:createItemNode(reward)
                local x = cellOffset + iconCellWidth * 0.5 + (i-1) * (iconCellWidth + cellOffset)
                local y = viewSize.height * 0.5
                itemNode:setPosition(cc.p(x, y))
                scrollView:addChild(itemNode)
            end
            if c_w < viewSize.width then
                scrollView:setPositionX(viewSize.width/2 - c_w/2)
                scrollView:setTouchEnabled(false)
            end
            self.ui["m_rewardList"..i]:addChild(scrollView)
        end
    end
end

return SkyTreeRewardCell