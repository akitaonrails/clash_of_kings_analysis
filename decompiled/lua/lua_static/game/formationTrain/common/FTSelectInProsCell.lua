-- @Author: yanwei
-- @Date: 2021-08-17 11:26:59
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-08-17 11:26:59
-- 阵法锦盒属性选择cell
local FTSelectInProsCell = class('FTSelectInProsCell', CCTableViewCell)

function FTSelectInProsCell:create()
    local cell = FTSelectInProsCell.new()
    CCBLoadFile('FTSelectInProsCell', cell)
    cell:initCell()
    return cell
end

function FTSelectInProsCell:initCell()
    self.m_selects = {}
    self.m_opens = {}
    self.control = FormationTrainCtr:getInstance()

    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		print("touchHandle", eventType, x, y)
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

function FTSelectInProsCell:refreshCell(info, idx, selects, opens)
    -- refresh
    self.m_info = info
    self.m_selects = selects
    self.m_opens = opens

    local isTitle = info.title
    self.m_nodeContent:setVisible(not isTitle)
    self.m_nodeTitle:setVisible(isTitle)
    local des = ''
    if isTitle and not info.data then
        des = info.dialog
    else
        local data = info.data
        local effect = data.effect
        local valuetype = effect.valuetype
        local dialog = effect.dialog
        local value = effect.value
        local strValue = self.control:getValueByValueType(value, valuetype)
        des = getLang(dialog)..' '..getLang('104776')..':'..strValue
    end
    self.m_lblDesc:setString(des)

    self:setSelectState()
    self:setOpenState()
end

function FTSelectInProsCell:onTouchBegan(x, y)
	self.touchPoint = ccp(x, y)
	if isTouchInside(self.m_bgSprite, x, y) then return true end
end

function FTSelectInProsCell:onTouchEnded(x, y)
	if ccpDistance(self.touchPoint, ccp(x, y)) > 20 then return end
	if isTouchInsideVis(self.m_yesBg, x, y) then
		self:select()
	elseif isTouchInsideVis(self.m_bgSprite, x, y) then
		self:open()
	end
end

function FTSelectInProsCell:setSelectState()
    -- 选择状态
    if self.m_info.title then
        return
    end
    local group = self.m_info.group
    local groupSelects = self.m_selects[group] or {}
    local selId = groupSelects[1]
    local data = self.m_info.data
    self.m_yesSprite:setVisible(selId == data.random.id)
end

function FTSelectInProsCell:select()
    -- 选择
    if self.m_info.title then
        return
    end
    local group = self.m_info.group
    self.m_selects[group] = {}
    local data = self.m_info.data
    self.m_selects[group][1] = data.random.id

    gNotifierCenter:trigger(Events.FTSelectInProsSelect)
end

function FTSelectInProsCell:setOpenState()
    if not self.m_info.title then
        return
    end
    local group = self.m_info.group
    local state = self.m_opens[group] or 0
    local angle = -90+180*state
    self.m_arrowsSprite:setRotation(angle)
end

function FTSelectInProsCell:open()
    -- 打开
    if not self.m_info.title then
        return
    end
    local group = self.m_info.group
    local state = self.m_opens[group] or 0
    self.m_opens[group] = (state+1)%2
    self:setOpenState()
    gNotifierCenter:trigger(Events.FTSelectInProsOpen)
end

return FTSelectInProsCell