--主题页 周年庆

local superClass =  require("game.ThemeGuide.ThemeGuideMainPage.ThemeGuideBasePage")
local ThemeGuideMainPage5 = class("ThemeGuideMainPage5",superClass)

local Utils = Drequire('game.formationTrain.utils.Utils')
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local  ThemeGuideResController = require("game.ThemeGuide.ThemeGuideResCollection.ThemeGuideResController").getInstance()

function ThemeGuideMainPage5:create(mainConfig)
	local view = ThemeGuideMainPage5.new()
	local ccbiName = mainConfig.theme_ccb

	utils.getExtendClass( "Template_ui" ):create(view,ccbiName..".ccbi",0,nil,true,{"onClickBtnIcon", "onClickReplay"})
	if view:initNode(mainConfig) then return view end
end

function ThemeGuideMainPage5:initNode(mainConfig)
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

		-- replays
		if not string.isNilOrEmpty(v.sub_info) and self.ui["m_btnReplay"..v.position] then
			local showGuide = ThemeGuideCtl:getCommonStorage(ThemeGuideCtl.StorageType.ResOpne,v.sub_info,false)
			local showReplay = ThemeGuideCtl:isOpenSubing(v) and showGuide == true
			self.ui["m_btnReplay"..v.position]:setVisible(showReplay)
		end
	end

 	return true
end

function ThemeGuideMainPage5:updateReplayByIdx(idx)
	if not string.isNilOrEmpty(idx) and self.ui["m_btnReplay"..idx] then
		self.ui["m_btnReplay"..idx]:setVisible(true)
	end
end

function ThemeGuideMainPage5:onClickReplay(pSender,type)
    local tag = pSender:getTag()
	local subConfigs = ThemeGuideCtl:getSubConfigByMain(self.mainConfig.id)
	for k,v in pairs(subConfigs) do
		if not string.isNilOrEmpty(v.sub_info) and tag == tonumber(v.position) and self.ui["m_btnReplay"..tag] then
			local backData = {}
			backData.guideId = v.sub_info
			backData.replay = true
			gNotifierCenter:trigger("msg_anniversaryOpenGuide_guide",backData )
			break
		end
	end
end

function ThemeGuideMainPage5:onEnter()
	gNotifierCenter:listen("MSG_UPDATE_FOG", self.updateFogView, self) --只用与打开ui时 刷新
	gNotifierCenter:listen("MSG_COLLECT_COLLECT", self.colletcTextFly, self) --收集

	ThemeGuideCtl:requestFogData(self.mainConfig.id)

	if  CCCommonUtilsForLua:isFunOpenByKey("theme_guide_daily_sign_open") then 
		ThemeGuideCtl:dailyCheckIn(self.mainConfig.id)
	end 
end

function ThemeGuideMainPage5:onExit()
	gNotifierCenter:ignore("MSG_UPDATE_FOG", self.updateFogView, self)
	gNotifierCenter:ignore("MSG_COLLECT_COLLECT", self.colletcTextFly, self)
end

return ThemeGuideMainPage5