--[[
	士兵进阶详情界面
	2018.5.29	Awen
]]--
local ArmyUpController = require("game.army.ArmyController")

local ArmyUpDetailView = class("ArmyUpDetailView", function()
    return PopupBaseView:create()
end)
ArmyUpDetailView.__index = ArmyUpDetailView

------------------------------------------ ArmyUpDetailView：主界面 Start --------------------------------------------
function ArmyUpDetailView.create( armyType )
	local view = ArmyUpDetailView.new()
	Drequire("game.army.ArmyUpDetailView_ui"):create(view, 0)

	if view:initView(armyType) == false then
		return nil
	end
  	return view
end

function ArmyUpDetailView:initView(armyType)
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

	-- 第一标题
	self.ui.m_titleLabel:setString(getLang('101552'))	--属性总览=101552
	-- 第二标题
	self.ui.m_titleLabel2:setString(getLang('101553'))	--获得概率=101553

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("151774"))	--151774=确定

	local _lvLabels = {self.ui.m_Label1, self.ui.m_Label2, self.ui.m_Label3, self.ui.m_Label4, self.ui.m_Label9}
	local _rateLabels = {self.ui.m_Label5, self.ui.m_Label6, self.ui.m_Label7, self.ui.m_Label8, self.ui.m_Label10}

	local data = ArmyController:getDataBase(armyType)
	local totalRate = 0
	for k,v in pairs(data) do
		totalRate = totalRate + v.rate
	end

	local totalCurLv,nextLv,maxLevel = ArmyController:getTotalLv(armyType)
	local rewardTable = ArmyController:getRewardEffect(armyType, totalCurLv)
	local maxRewardTable = ArmyController:getRewardEffect(armyType, maxLevel)
	
	local index = 1
	-- for k,v in pairs(data) do
	for i=0,#data do
		local v = data[i]
		local curEffect = 0
		-- 获取等级加成
		local effect = ArmyController:getEffect(v.skillId, v.curLv)
		if effect then
			local list = string.split(effect.effect, '|')
			if list then
				local item = string.split(list[1], ';')
				if item and #item==2 then
					curEffect = curEffect + tonumber(item[2])
				end
			end
		end
		-- 获取奖励加成
		if rewardTable then
			local rewardEffect = tonumber(rewardTable[v.effect]) or 0
			curEffect = curEffect + rewardEffect
		end

		-- 获取最高级加成
		local maxEffect = 0
		local effectMax = ArmyController:getEffect(v.skillId, v.maxLv)
		if effectMax then
			local list = string.split(effectMax.effect, '|')
			if list then
				local item = string.split(list[1], ';')
				if item and #item==2 then
					maxEffect = maxEffect + tonumber(item[2])
				end
			end

			if maxRewardTable then
				local rewardEffect = tonumber(maxRewardTable[v.effect]) or 0
				maxEffect = maxEffect + rewardEffect
			end
		end

		_lvLabels[index]:setString(getLang(v.dialog_all, string.format('%.1f',curEffect), string.format('%.1f',maxEffect)))
		_rateLabels[index]:setString(getLang(v.dialog_rate, string.format('%.1f', (v.rate * 100.0 / totalRate))))
		index = index + 1
	end

	return true
end

function ArmyUpDetailView:onOkButtonClick(  )
	PopupViewController:call("removePopupView", self)
end

function ArmyUpDetailView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function ArmyUpDetailView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
		self:onOkButtonClick()
	end
end


return ArmyUpDetailView