--[[ 
    14级天使兵解锁
    @author: Awen
    @date: 2020-08-05
 ]]
local AngelArmyUnlockView = class("AngelArmyUnlockView", function() return ArcPopupBaseView:call("create") end)

function AngelArmyUnlockView.create(data)
    local view = AngelArmyUnlockView.new()
    Drequire("game.army.angel.AngelArmyUnlockView_ui"):create(view)
    if view:initView(data) == false then
        return nil
    end
    return view
end

function AngelArmyUnlockView:initView(data)
    if data == nil then
        return false
    end
    self.buildingKey = data.key
    self.items = {}
    for _,v in ipairs(string.split(data.items, "|") or {}) do
        local item = string.split(v, ";")
        if #item >= 2 then
            table.insert(self.items, {type = 1, itemId = item[1], needValue = atoi(item[2])})
        end
    end
    
    -- 描述
    local viewSize = self.ui.m_nodeDesc:getContentSize()
    local descScrollView = cc.ScrollView:create()
    descScrollView:setViewSize(viewSize)
    descScrollView:ignoreAnchorPointForPosition(true)
    descScrollView:setDirection(1)
    descScrollView:setClippingToBounds(true)
    descScrollView:setBounceable(true)
    self.ui.m_nodeDesc:addChild(descScrollView)

    local contentLabel = cc.Label:create()
    contentLabel:setAnchorPoint(cc.p(0, 0))
    contentLabel:setSystemFontSize(20)
    contentLabel:setColor(cc.c3b(182, 209, 234))
    contentLabel:setString(getLang("9712445"))
    contentLabel:setDimensions(viewSize.width, 0)
    contentLabel:setAnchorPoint(cc.p(0,0))
    descScrollView:addChild(contentLabel)

    local labelSize = contentLabel:getContentSize()
    descScrollView:setContentSize(cc.size(viewSize.width, labelSize.height))
    descScrollView:setContentOffset(ccp(0, viewSize.height - labelSize.height))

    -- 
    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
    if layer then
        layer:call("onMoveToBuildAndOpen", self.buildingKey, 1)
        layer:call("stopShadow", self.buildingKey)
    end
    return true
end

function AngelArmyUnlockView:upadteInfo()
    local allEnough = true
    for _,v in ipairs(self.items or {}) do
        if v.type == 1 then
            local tinfo = ToolController:call("getToolInfoByIdForLua", atoi(v.itemId))
            v.name = tinfo:call("getName")
            v.picName = string.format("%s.png", tinfo:getProperty("icon"))
            v.isEnough = tinfo:call("getCNT") >= v.needValue
        else
            v.name = CCCommonUtilsForLua:call("getResourceNameByType", v.itemId)
            v.picName = CCCommonUtilsForLua:call("getResourceIconByType", v.itemId)
            v.isEnough = CCCommonUtilsForLua:call("isEnoughResourceByType", v.itemId, v.needValue)
        end
        if allEnough and v.isEnough == false then
            allEnough = false
        end
    end
    self.ui:setTableViewDataSource("m_tableView", self.items)
    self.ui.m_btn:setEnabled(allEnough)
end

function AngelArmyUnlockView:onEnter()
    UIComponent:call("showResourceBar", true)
    self:upadteInfo()
end

function AngelArmyUnlockView:onExit()
end

function AngelArmyUnlockView:onClickBtn()
    require("game.army.angel.AngelArmyController").getInstance():reqUnlock(self.buildingKey)
end

return AngelArmyUnlockView