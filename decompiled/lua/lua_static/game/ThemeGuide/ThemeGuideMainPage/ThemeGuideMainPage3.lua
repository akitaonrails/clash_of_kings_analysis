--主题页 斋月

local superClass =  require("game.ThemeGuide.ThemeGuideMainPage.ThemeGuideBasePage")
local ThemeGuideMainPage3 = class("ThemeGuideMainPage3",superClass)

local Utils = Drequire('game.formationTrain.utils.Utils')
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()

function ThemeGuideMainPage3:create(mainConfig)
	local view = ThemeGuideMainPage3.new()
	local ccbiName = mainConfig.theme_ccb

	utils.getExtendClass( "Template_ui" ):create(view,ccbiName..".ccbi",0,nil,true,{"onClickBtnIcon","onControlFD"})
	if view:initNode(mainConfig) then return view end
end

function ThemeGuideMainPage3:onControlFD()
	Dprint("@onControlFD")

	if self.hasSign == "1" then
		 return  
	end 

	ThemeGuideCtl:dailyCheckInData(self.mainConfig.id)
end 

function ThemeGuideMainPage3:initNode(mainConfig)
	self.icons = {}
	self.mainConfig = mainConfig
	local subConfigs = ThemeGuideCtl:getSubConfigByMain(mainConfig.id)
	for k,v in pairs(subConfigs) do --这里初始化迷雾  根
		if self.ui["m_node"..v.position] then
			self.ui["m_node"..v.position]:removeAllChildren()

			local path = self.getThemeGuideIconList()[tostring(v.type)]
			local iconItem = Drequire(path):create(v,self.ui["m_node"..v.position])
			self.ui["m_node"..v.position]:addChild(iconItem)
			self.icons[v.id] = iconItem
			self.ui["m_node"..v.position]:setVisible(true)
		end
	end
  
    local spine =  utils.createSpineAnimation("sk_zy_liuxing.atlas","zy_liuxing.json")
    --m_pNodeEffect
    if spine then 
        spine:setAnimation(0, "animation", true)
        self.ui.m_pNodelihua:addChild(spine)
    end 
	

	local spine =  utils.createSpineAnimation("sk_zy_gouhuo.atlas","zy_gouhuo.json")
    --m_pNodeEffect
    if spine then 
        spine:setAnimation(0, "animation", true)
        self.ui.m_pNodeFire:addChild(spine)
    end 

 	return true
end

function ThemeGuideMainPage3:onEnter()
	gNotifierCenter:listen("MSG_UPDATE_FOG", self.updateFogView, self) --只用与打开ui时 刷新
	gNotifierCenter:listen("MSG_COLLECT_COLLECT", self.colletcTextFly, self) --收集
	
	ThemeGuideCtl:requestFogData(self.mainConfig.id)

	if  CCCommonUtilsForLua:isFunOpenByKey("theme_guide_daily_sign_open") then 
		ThemeGuideCtl:dailyCheckIn(self.mainConfig.id)
		gNotifierCenter:listen("MSG_UPDATE_DAILY_SIGN", self.updateDailySign, self) --只用与打开ui时 刷新
	end 

	ThemeGuideCtl:updateNextStoryCondifig(self.mainConfig.id) --这里是针对斋月的修改，后期可优化为多态
end

function ThemeGuideMainPage3:onExit()
	gNotifierCenter:ignore("MSG_UPDATE_FOG", self.updateFogView, self)
	gNotifierCenter:ignore("MSG_COLLECT_COLLECT", self.colletcTextFly, self)

	if  CCCommonUtilsForLua:isFunOpenByKey("theme_guide_daily_sign_open") then 
		gNotifierCenter:ignore("MSG_UPDATE_DAILY_SIGN", self.updateDailySign, self) --只用与打开ui时 刷新
    end 
end

function ThemeGuideMainPage3:updateDailySign(state)
	if not self.dailySingSpine then 
		self.dailySingSpine =  utils.createSpineAnimation("sk_zy_fudai.atlas","zy_fudai.json")
        --m_pNodeEffect
		if self.dailySingSpine then 
			self.ui.m_pNodeFD:addChild(self.dailySingSpine)
		end 
	end 

	self.hasSign = state.hasSign

	if self.hasSign == "1" then 
		self.ui.m_pNodeFD:setVisible(false)
	else 
		self.ui.m_pNodeFD:setVisible(true)
		self.dailySingSpine:setAnimation(0, "animation", true)
	end 
end 

return ThemeGuideMainPage3