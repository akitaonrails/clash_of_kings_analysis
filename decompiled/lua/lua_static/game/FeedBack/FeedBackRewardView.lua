local FeedBackRewardView = class("FeedBackRewardView",
    function()
        return PopupBaseView:create()
    end
)
FeedBackRewardView.__index = FeedBackRewardView

function FeedBackRewardView:create(info)
    local view = FeedBackRewardView.new()
    Drequire("game.FeedBack.FeedBackRewardView_ui"):create(view, 0)
    if view:initView(info) then
        return view
    end
end

function FeedBackRewardView:initView(info)
    self.m_info = info

    local desTbl = CCCommonUtilsForLua:getPropDictByIdGroup("payuicontrol", "99043")

    self.ui.m_titleLabel:setString(getLang("9441408"))
    self.ui.m_desLabel:setString(getLang(desTbl.k1))

    self.rewardList = {}
    for i = 1, 3 do
        local rewardList = string.split(desTbl["k"..(i+1)] or "", "|")
        if #rewardList > 0 then
            local tbl = {}
            for _, id_num in pairs(rewardList) do
                local tmp = string.split(id_num, ";")
                if tmp[1] and tmp[2] then
                    tbl[#tbl+1] = {
                        itemId = tmp[1],
                        num = tonumber(tmp[2]),
                        type = 0,
                    }
                end
            end
            self.rewardList[i] = tbl
        end
    end
    self:initRewardList()
    return true
end

function FeedBackRewardView:onEnter()
    
end

function FeedBackRewardView:onExit()
    -- self:getScheduler():unscheduleScriptEntry(self.m_entryId)

    -- unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function FeedBackRewardView:onTouchBegan(x, y)
    -- dump("FeedBackRewardView onTouchBegan ~~~~~~~~~~~~~~")
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
        return true
    end

    return false
end

function FeedBackRewardView:onTouchMoved(x, y)
    -- dump("FeedBackRewardView onTouchMoved ~~~~~~~~~~~~~~")
end

function FeedBackRewardView:onTouchEnded(x, y)
    -- dump("FeedBackRewardView onTouchEnded ~~~~~~~~~~~~~~")
    if self.touchType == 1 and not touchInside(self.ui.m_touchNode, x, y) then
        self:call("closeSelf")
    end
end

function FeedBackRewardView:onCloseButtonClick()
    self:call("closeSelf")
end

function FeedBackRewardView:initRewardList()
    for i = 1, 3 do
        local titleLbl = self.ui["m_dTitleLabel"..i]
        local rewardNode = self.ui["m_listNode"..i]
        local data = self.rewardList[i]
        if data then
            titleLbl:setVisible(true)
            rewardNode:setVisible(true)
            titleLbl:setString(getLang(tostring(137632 + i)))

            self:createRewardList(rewardNode, data)
        else
            titleLbl:setVisible(false)
            rewardNode:setVisible(false)
        end
    end
end

-- function FeedBackRewardView:
local iconSize = 100
function FeedBackRewardView:createRewardList(baseNode, rewardList)
    local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
    if #rewardList <= 5 then
        for i, itemData in pairs(rewardList) do
            local node = LibaoCommonFunc.createCommonItem(itemData, 100, baseNode)
            baseNode:addChild(node)
            node:setPosition(cc.p((iconSize)*(i - 0.5), iconSize*0.5))
        end
    else
        local scrollView = cc.ScrollView:create()
        local viewSize = baseNode:getContentSize()
        scrollView:setViewSize(viewSize)
        scrollView:setPosition(CCPoint(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(0)
        scrollView:setClippingToBounds(true)
        scrollView:setBounceable(true)
        baseNode:addChild(scrollView)

        for i, itemData in pairs(rewardList) do
            local node = LibaoCommonFunc.createCommonItem(itemData, 100, baseNode)
            scrollView:addChild(node)
            node:setPosition(cc.p((iconSize)*(i - 0.5), iconSize*0.5))
        end
    end
end




return FeedBackRewardView