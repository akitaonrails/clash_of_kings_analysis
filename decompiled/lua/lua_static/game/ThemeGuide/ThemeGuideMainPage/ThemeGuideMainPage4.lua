--主题页 敦煌2

local superClass =  require("game.ThemeGuide.ThemeGuideMainPage.ThemeGuideBasePage")
local ThemeGuideMainPage4 = class("ThemeGuideMainPage4",superClass)

local Utils = Drequire('game.formationTrain.utils.Utils')
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local  ThemeGuideResController = require("game.ThemeGuide.ThemeGuideResCollection.ThemeGuideResController").getInstance()

function ThemeGuideMainPage4:create(mainConfig)
	local view = ThemeGuideMainPage4.new()
	local ccbiName = mainConfig.theme_ccb

	utils.getExtendClass( "Template_ui" ):create(view,ccbiName..".ccbi",0,nil,true,{"onClickBtnIcon"})
	if view:initNode(mainConfig) then return view end
end

function ThemeGuideMainPage4:initNode(mainConfig)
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

	--m_pNodeEffect
	local spine =  utils.createSpineAnimation("sk_dh2_ribbon.atlas","dh2_ribbon.json")
    if spine then 
        spine:setAnimation(0, "animation", true)
        self.ui.m_pNodeRibbon:addChild(spine)
    end 

 	return true
end

function ThemeGuideMainPage4:onEnter()
	gNotifierCenter:listen("MSG_UPDATE_FOG", self.updateFogView, self) --只用与打开ui时 刷新
	gNotifierCenter:listen("MSG_COLLECT_COLLECT", self.colletcTextFly, self) --收集

	ThemeGuideCtl:requestFogData(self.mainConfig.id)

	ThemeGuideResController:requestCollectdata()
end

function ThemeGuideMainPage4:onExit()
	gNotifierCenter:ignore("MSG_UPDATE_FOG", self.updateFogView, self)
	gNotifierCenter:ignore("MSG_COLLECT_COLLECT", self.colletcTextFly, self)
end

return ThemeGuideMainPage4