local NewbeeCastlePopupView = class("NewbeeCastlePopupView",
    function()
        return PopupBaseView:create()
    end
)
NewbeeCastlePopupView.__index = NewbeeCastlePopupView
ccb["NewbeeCastlePopupView"] = ccb["NewbeeCastlePopupView"] or {}
function NewbeeCastlePopupView:create(dict)
    if not dict then
        dump("NewbeeCastlePopupView:create 11111111111 ")
        return
    end
    local tmp = dict:objectForKey("castleLevelUp")
    local level = nil
    if tmp then
        level = tmp:getValue()
    end
    if not level then
        dump("NewbeeCastlePopupView:create 2222222222 ")
        return
    end
    local view = NewbeeCastlePopupView.new()
    Drequire("game.activity.NewbeeCastle.NewbeeCastlePopupView_ui"):create(view, 0)
    if view:initView(level) then
        return view
    end
end

function NewbeeCastlePopupView:initView(level)
    -- dump(" NewbeeCastlePopupView:initView(level: "..tostring(level))
    self.m_level = level
    self:initRewardListData()
    if self.rewardInfo == nil then
        return false
    end

    self.ui.m_lvLabel:setString(level)

    self.animationManager = ccb["NewbeeCastlePopupView"]["mAnimationManager"]
    self.animationManager:runAnimationsForSequenceNamed("enterAni")
    -- self.animationManager:setAnimationCompletedCallback(delete)
    local descNode = CommonItemDescNode:call("create", "", "", false)
    self.ui.m_showDescNode:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("110031"))  --110031=确定
    self.ui.m_titleLabel:setString(getLang("9401199"))
    self.ui.m_tipsLbl:setString(getLang("9401349"))

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer:setSwallowsTouches(true)

    return true
end


function NewbeeCastlePopupView:onEnter()
    -- 获取数据

end

function NewbeeCastlePopupView:onExit()

end

-- function NewbeeCastlePopupView:update(dt)
-- end

function NewbeeCastlePopupView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function NewbeeCastlePopupView:onTouchMoved(x, y)

end

function NewbeeCastlePopupView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchNode, x, y)==false then
        PopupViewController:call("removeLastPopupView")
    end
end

function NewbeeCastlePopupView:onOkBtnClick()
    PopupViewController:call("removeLastPopupView")
end

function NewbeeCastlePopupView:initRewardListData()
    local data = NewbeeCastleController:getXMLData()
    local rewardInfo = nil
    for i, info in pairs(data) do
        local level = tonumber(info.level)
        if self.m_level == level then
            local tmp1 = string.split(info.item, "|")
            local tmp2 = string.split(info.num, "|")
            local reward = {}
            for key, id in pairs(tmp1) do
                if tmp2[key] then
                    reward[#reward + 1] = {
                        type = 0,
                        itemId = id,
                        num = tonumber(tmp2[key])
                    }
                end
            end
            rewardInfo = reward
            break
        end
    end

    local function _touchFunc(beShow, itemData, x, y)
        if beShow then
            self.descNode:setVisible(true)
            local itemId = itemData.itemId
            local name = CCCommonUtilsForLua:getPropById(itemId, "name")
            local content = CCCommonUtilsForLua:getPropById(itemId, "description")
            self.descNode:call("setItemNameAndContent", getLang(name), getLang(content))
            local contentSize = self.descNode:getContentSize()
            self.descNode:setPositionY(y + contentSize.height*0.5)
        else
            self.descNode:setVisible(false)
        end
    end

    if rewardInfo then
        for key, item in pairs(rewardInfo) do
            item.touchFunc = _touchFunc
            item.parent = self.ui.m_listNode
        end

        self.ui:setTableViewDataSource("m_pTableView8", rewardInfo)
    end
    self.rewardInfo = rewardInfo
end
--------------------------------------------- 月卡模块End ---------------------------------------------------------
return NewbeeCastlePopupView



