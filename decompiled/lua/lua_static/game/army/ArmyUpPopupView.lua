--[[
	士兵进阶弹出框
	2018.5.30	Awen
]]--

local ArmyUpController = require("game.army.ArmyController")

local ArmyUpPopupView = class("ArmyUpPopupView", function()
    return PopupBaseView:create()
end)
ArmyUpPopupView.__index = ArmyUpPopupView

------------------------------------------ ArmyUpPopupView：主界面 Start --------------------------------------------
function ArmyUpPopupView.create( armyType,pos )
	local view = ArmyUpPopupView.new()
	Drequire("game.army.ArmyUpPopupView_ui"):create(view, 0)

	if view:initView(armyType,pos) == false then
		return nil
	end
  	return view
end

function ArmyUpPopupView:initView(armyType,pos)
	Dprint('ArmyUpPopupView:initView',armyType,pos)
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
    touchNode:call("setSwallowsTouches" , true)

	-- 标题
	self.ui.m_titleLabel:setString(getLang('101625'))	--101625=恭喜！属性提升了！

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("151774"))	--151774=确定

	local data = ArmyController:getDataBase(armyType)
	if data and data[pos] then
		local d = data[pos]
		local oldLv = tonumber(d.oldLv) or 0
		local curLv = tonumber(d.curLv) or 0
		d.oldLv = d.curLv
		self.ui.m_Label1:setString('Lv.'..oldLv)
		self.ui.m_Label2:setString('Lv.'..curLv)

		local effect1 = ArmyController:getEffect(d.skillId, oldLv)
		if effect1 then
			local item = string.split(effect1.effect, ';')
			if item and #item==2 then
				self.ui.m_Label3:setString(getLang(item[1], item[2]))
			end
		end

		local effect2 = ArmyController:getEffect(d.skillId, curLv)
		dump(effect2,'afasfasf curLv '..d.skillId..'  '..curLv)
		if effect2 then
			local item = string.split(effect2.effect, ';')
			if item and #item==2 then
				if oldLv==0 then
					self.ui.m_Label3:setString(getLang(item[1], 0))
				end
				self.ui.m_Label4:setString(getLang(item[1], item[2]))
			end
		end
	end
	return true
end

function ArmyUpPopupView:onOkButtonClick(  )
	CCSafeNotificationCenter:call("postNotification", "ArmyUpCell.hideLight")
	PopupViewController:call("removePopupView", self)
end

function ArmyUpPopupView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function ArmyUpPopupView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
		self:onOkButtonClick()
	end
end


return ArmyUpPopupView