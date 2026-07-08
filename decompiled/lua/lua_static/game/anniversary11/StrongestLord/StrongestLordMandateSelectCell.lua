local StrongestLordMandateSelectCell = class("StrongestLordMandateSelectCell", function()
    return cc.Layer:create()
end)

function StrongestLordMandateSelectCell:create()
	local view = StrongestLordMandateSelectCell.new()
    Drequire("game.anniversary11.StrongestLord.StrongestLordMandateSelectCell_ui"):create(view)
    view:initView()
	return view
end

function StrongestLordMandateSelectCell:ctor()
    
end

function StrongestLordMandateSelectCell:onEnter()
    -- registerScriptObserver(self, self.refreshSelect, "StrongestLordMandateSelectCell_onSelect")
end

function StrongestLordMandateSelectCell:onExit()
    -- CCSafeNotificationCenter:unregisterScriptObserver(self, "StrongestLordMandateSelectCell_onSelect")
end

function StrongestLordMandateSelectCell:initView()
    self.ctrl = require("game.anniversary11.StrongestLord.StrongestLordController2025").getInstance()

    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
end

function StrongestLordMandateSelectCell:refreshCell(view, effectData, array, index)
    self.m_view = view
    self.m_index = index
    self.m_array = array
    for i=1,4 do
        local info = array[i]
        if not info then
            self.ui["m_mainNode"..i]:setVisible(false)
        else
            self.ui["m_mainNode"..i]:setVisible(true)
            self.ui["m_spSelect"..i]:setVisible(info.select)
            local config = self.ctrl:getChooseConfigById(info.info.id)
            self.ui["m_lbName"..i]:setString(getLang(config.group_name))
            self.ui["m_spIcon"..i]:setSpriteFrame(CCLoadSprite:call("loadResource", config.group_icon..".png"))
            self.ui["m_spIcon"..i]:setScale(0.45)
            self.ui["m_spHot"..i]:setVisible(config.hot == "1")
            self.ui["m_lbHot"..i]:setString("HOT")
            local temp_array = self.ctrl:setEffectData(info.info)
            self.ui["m_spUp"..i]:setVisible(#temp_array > 0)
        end
    end
    if effectData and effectData.index == index and #effectData.array > 0 then
        self:setDesNodePos(true, effectData.smallIndex, effectData.array)
        return
    end
    self:setDesNodePos(false)
end

function StrongestLordMandateSelectCell:onTouchBegan(x, y)
    for i=1,4 do
        if self.ui["m_mainNode"..i]:isVisible() then
            local node = self.ui["m_spBg"..i]
            if isTouchInside(node, x, y) then
                self.m_touchPoint = ccp(x, y)
                return true
            end
        end
    end
	return false
end

function StrongestLordMandateSelectCell:onTouchEnded(x, y)
    for i=1,4 do
        if self.ui["m_mainNode"..i]:isVisible() then
            local node = self.ui["m_spBg"..i]
            if (ccpDistance(self.m_touchPoint, ccp(x, y)) < 10) and isTouchInside(node, x, y) then 
                local data = self.m_array[i]
                if not data.select then
                    if self.ctrl:checkTaskGroup(data.info.group) then
                        data.select = not data.select
                        self.ui["m_spSelect"..i]:setVisible(data.select)
                        local effectData = {}
                        effectData.index = self.m_index
                        effectData.id = data.info.id
                        effectData.select = data.select
                        effectData.array = self.ctrl:setEffectData(data.info)
                        effectData.smallIndex = i
                        self.m_view:refreshSelect(effectData)
                    else
                        LuaController:flyHint("", "", getLang("52792907"))
                    end
                    break
                end
            end
        end
    end
end

function StrongestLordMandateSelectCell:setDesNodePos(isShow, index, array)
    self.ui.m_desNode:setVisible(isShow)
    if index then
        for i=1,4 do
            self.ui["m_arrowSpr"..i]:setVisible(i == index)
        end
    end
    if isShow then
        local info = self.m_array[index]
        local config = self.ctrl:getChooseConfigById(info.info.id)
        self.ui.m_nameLabel:setString(getLang(config.group_name))
        self.ui:setTableViewDataSource("m_tableView", array)
    end
end

function StrongestLordMandateSelectCell:refreshSelect(dict)
    local tbl = dictToLuaTable(dict)
    local isSelect = false
    for index, value in ipairs(self.m_array) do
        if tbl.id ~= value.info.id then
            value.select = false
            self.ui["m_spSelect"..index]:setVisible(value.select)
        end
    end
    if tbl.index ~= self.m_index then
        self:setDesNodePos(false)
    end
end

return StrongestLordMandateSelectCell