
local superClass = Drequire("game.TheHeavens.TheHeavensMainView")
local TheHeavensLevelUpView = class("TheHeavensLevelUpView", superClass)

local LabelSmoker = require("Editor.LabelSmoker")
local MarqueeSmoker = require("Editor.MarqueeSmoker")
local ButtonSmoker = require("Editor.ButtonSmoker")

local MSG_TOOL_CHANGE = "msg.tool.change"

function TheHeavensLevelUpView:create(toView, lastInfoData)
	return superClass:create(toView, lastInfoData)
end

function TheHeavensLevelUpView:initView()
	superClass.initView(self)

	self.ui.m_nodeProcess:setVisible(true)
	self.ui.m_zdlDesc:setVisible(true)
	self.ui.m_zdlDesc:setString(getLang("683837"))
	self.selectedPageIdx = 1
	if self.getMgrIns():isUIV2NewOpen() then
		if not CCCommonUtilsForLua:isFunOpenByKey("sky_city_v2") then
			self.ui.m_switch3:setVisible(false)
			local posXTbl = {430,200,100}
			for index = 1, 3 do
				if index~=3 then
					self.ui["m_switch"..index]:setPositionX(posXTbl[index])
				end
			end
		end
		local infoData = self.getMgrIns():getInfo()
		local skyCityGuide = infoData and infoData.sky_city_guide or ""
		self:updateSkyCityOpen(skyCityGuide)
		LuaScriptGuideController:getInstance():addUI("SkyExplore_Btn", self.ui.m_switch2)
		LuaScriptGuideController:getInstance():addUI("SkyHome_Main_Btn", self.ui.m_switch3)
		LuaScriptGuideController:getInstance():addUI("SkyLevelUp_PUW_LevelUp", self.ui.m_btnUpgrade)
	end
	local x,y= self.ui.m_switch1:getPosition()
	self.ui.m_selectLight:setPositionX(x)
	if self.getMgrIns():isUIV2Open() and not self.getMgrIns():isUIV2NewOpen() then
		utils.attachBgToLabel(self.ui.m_lbUp, "technology_11.png")
		utils.attachBgToLabel(self.ui.m_tansuo, "technology_11.png")
	end

	self.ui.m_pControlButton110:setVisible(false)
	-- self:runAction(utils.getDelayAction(2,function (  ) 
	-- 	self:showLevelupAnimation()
	-- end))
	self:addSpine()

	return true
end

function TheHeavensLevelUpView:updateView(params)
	local tbl = superClass.updateView(self, params)

	self.ui.m_lblPowerProcessDes:setString(getLang("683838"))
	self.ui.m_lblNowLvDes:setString(getLang("52027146"))

	-- string.format( "%s/%s", CC_CMDITOA(atoi(tbl.curPower)), CC_CMDITOA(atoi(tbl.needPower)))
	self.ui.m_lblPowerProcess:setString(tbl.needPower)
	self.ui.m_zdlTxt:setString(utils.splitNum( tbl.curPower ))
	self.ui.m_zdlTxt:setColor( tonumber(tbl.curPower or 0) < tonumber(tbl.needPower or 0) and cc.RED or cc.WHITE )
	self.ui.m_lblPowerProcess:setColor(cc.WHITE)
  
	if self.exploreLv < self.thCtrl.maxLevel then 
		self.ui.m_lblGoodsNum:setString(string.format( "%s/%s", CC_ITOA_2K(atoi(tbl.curCrystal)), CC_CMDITOA(atoi(tbl.needCrystal))))
		self.ui.m_lblGoodsNum:setColor(atoi(tbl.curCrystal) >= atoi(tbl.needCrystal) and cc.GREEN or cc.RED)
	else 
		local str = string.format("%s",CC_CMDITOA(atoi(tbl.curCrystal)))
		self.ui.m_lblGoodsNum:setString(str)
		self.ui.m_lblGoodsNum:setColor(cc.GREEN)
	end 

	if self.getMgrIns():isUIV2NewOpen() then
		self:updateSkyCityOpen(tbl.sky_city_guide)
	end
end

function TheHeavensLevelUpView:updateNumber()

	self.m_toolChange = true
end

function TheHeavensLevelUpView:updateSkyCityOpen(skyCityGuide)
	local skyCityOpen = self.getMgrIns():checkSkyCityOpen(skyCityGuide)
	self.ui.m_btnLock3:setVisible(not skyCityOpen)
end

-- function TheHeavensLevelUpView:onCloseGetView()

-- 	if self.m_toolChange then
-- 		PopupViewController:call("removePopupView", self)
-- 		local view = Drequire("game.TheHeavens.TheHeavensLevelUpView"):create("levelup")
-- 		PopupViewController:addPopupInView(view)
-- 	end
-- end

function TheHeavensLevelUpView:onEnter()
	superClass.onEnter(self)
	UIComponent:call('hideReturnBtn')

	-- registerScriptObserver(self,self.updateNumber, MSG_TOOL_CHANGE)
	-- ToolController:getItemGetMethodViewExitEvent():add(self.onCloseGetView, self)
end

function TheHeavensLevelUpView:onExit()
	-- unregisterScriptObserver(self, MSG_TOOL_CHANGE)
	-- ToolController:getItemGetMethodViewExitEvent():remove(self.onCloseGetView, self)

	superClass.onExit(self)
end

function TheHeavensLevelUpView:createRewardTableView()
end

function TheHeavensLevelUpView:addHeroAndDragon(info, parent)
end

function TheHeavensLevelUpView:onSwitch1(pSender, event)
end

function TheHeavensLevelUpView:onSwitch2(pSender, event)
	self.thCtrl:changeTabByIndex(1, 2, self.m_lastInfoData, self)--探索
end
	
function TheHeavensLevelUpView:onSwitch(pSender, event)
	local tag = pSender:getTag()
	self.thCtrl:changeTabByIndex(self.selectedPageIdx, tag, self.m_lastInfoData, self)
end

-- 获取引导结点
function TheHeavensLevelUpView:getGuideNode( key )
	if key == 'LUA_THLU_up' then
		return self.ui.m_btnUpgrade
	elseif key == 'LUA_THLU_info' then
		return self.ui.m_progressNode1
	elseif key == 'LUA_THM_explore' then
		return self.ui.m_switch2
	elseif key == 'AC_back' then
		return self.ui.m_popupReturnBtn1
	end
end

return TheHeavensLevelUpView
