--[[
    荣耀殿堂-赛季冠军界面-新Cell
    EventCenterChampionNewCell
]]

local EventCenterChampionNewCell = class("EventCenterChampionNewCell", cc.Layer)

function EventCenterChampionNewCell:create()
    local view = EventCenterChampionNewCell.new()
    Drequire("game.EventCenter.EventCenterChampionNewCell_ui"):create(view)
    if view:initView() then
        return view
    end
    return false
end

function EventCenterChampionNewCell:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "EventCenter_face")

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:setSwallowsTouches(false)
    return true
end

function EventCenterChampionNewCell:onEnter()

end

function EventCenterChampionNewCell:onExit()

end

function EventCenterChampionNewCell:refreshCell(cellInfo, idx)
    self.cellData = cellInfo

    for k=1, 3 do
        if cellInfo[k] then
            self.ui["m_nodeHead" .. k]:setVisible(true)
            self.ui["m_name" .. k]:setString(cellInfo[k].player.name)
            self:addHead(cellInfo[k], k)
        else
            self.ui["m_nodeHead" .. k]:setVisible(false)
        end
    end
end

function EventCenterChampionNewCell:addHead(data,  k)
    if data.player.icon == nil then
        data.player.icon = "g044"
    end
    local info_pic      = data.player.pic or data.player.icon
	local info_picVer   = data.player.picVer or ""
	local info_uid      = data.player.uid
    local info_picfraId = ""
    local headSpr = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 95)
    self.ui["m_head" .. k]:removeAllChildren()
    self.ui["m_head" .. k]:addChild(headSpr)
end

function EventCenterChampionNewCell:onClickMember(k)
    -- 打开玩家信息界面
    local data = self.cellData[k]
    if data then
        if data.player.uid and data.player.uid ~= "" then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("GeneralsPopupView"), "name")
            dict:setObject(CCString:create(data.player.uid), "uid")
            LuaController:call("openPopViewInLua", dict)
        else
            -- 105716=这位领主不存在或者已改名，无法查看信息！
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("105716"))
        end
    end
end

function EventCenterChampionNewCell:onTouchBegan(x, y)
    self.m_startTouchPt = cc.p(x, y)
    if (touchInside(self.ui.m_bg1, x, y)
    or touchInside(self.ui.m_bg2, x, y)
    or touchInside(self.ui.m_bg3, x, y))
    and touchInside(self.cellData[1].tableView, x, y) then
        return true
    end

    return false
end

function EventCenterChampionNewCell:onTouchMoved(x, y)

end

function EventCenterChampionNewCell:onTouchEnded(x, y)
    if (cc.pGetDistance(self.m_startTouchPt, cc.p(x, y)) > 10) then
        return
    end
    if touchInside(self.ui.m_bg1, x, y) then
        self:onClickMember(1)
    elseif touchInside(self.ui.m_bg2, x, y) then
        self:onClickMember(2)
    elseif touchInside(self.ui.m_bg3, x, y) then
        self:onClickMember(3)
    end 
end

return EventCenterChampionNewCell
