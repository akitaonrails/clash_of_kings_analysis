--2323双旦主题页

local Utils = Drequire('game.formationTrain.utils.Utils')
local ThemePage2023View = class("ThemePage2023View", function( )
	  return PopupBaseView:create()
end)
local  ThemePage2023Ctl = require("game.activity.ThemePage2023.ThemePage2023Ctl").getInstance()
function  ThemePage2023View:ctor()
   self.isBaitian = false
   
end

function ThemePage2023View:create(isPlayGuoduAni)
	local view = ThemePage2023View.new()
	CCLoadSprite:call("loadDynamicResourceByName", "ThemePage2023_face")
	utils.getExtendClass( "Template_ui" ):create(view,"ThemePage2023View.ccbi",0,nil,true, {"onClickBtnJump","onClickBtnReward"})
    if view:initNode(isPlayGuoduAni) then return view end
end
--从第一次点击”王之征程“的任务气泡 跳转到该界面播放动画，更换背景过度特效
function ThemePage2023View:playGuoDuAni()
	local ani = utils.createSpine( "ThemePage2023_guodu" )
	if ani then
		self.ui.m_nodeAniGuodu:addChild(ani)
	    ani:setAnimation(0, "animation1", false)
	end
	
	--播放过度动画
	local function playResult()
		self.isBaitian = true
		self:refreshUI()
	end
	runTimeDelayFunc(self, playResult, 3)
end
function ThemePage2023View:initNode( isPlayGuoduAni) 
	local ani = utils.createSpine( "ThemePage2023_lu" )
	if ani then
		self.ui.m_nodeLu:addChild(ani)
		self.aniLu = ani
	end
    self:createPicScrollView()
	if isPlayGuoduAni then
		self:playGuoDuAni()
	else
		self:refreshUI()
	end
    return true
end
function ThemePage2023View:createPicScrollView()
    local scrollView = cc.ScrollView:create()
	local viewSize = self.ui.m_nodeScroll:getContentSize()
	viewSize = CCSize(viewSize.width, viewSize.height)
	scrollView:setViewSize(viewSize)
	scrollView:setPosition(CCPoint(0,0))
	scrollView:setScale(1.0)
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
	scrollView:setBounceable(false)
	self.ui.m_nodeScroll:addChild(scrollView)
	self.ui.m_nodeUI:removeFromParent()
    scrollView:addChild(self.ui.m_nodeUI)
	self.ui.m_nodeUI:setAnchorPoint(0,0)
	local contentSize = self.ui.m_nodeUI:getContentSize()
    scrollView:setContentSize(contentSize)
	local a =  viewSize.height - contentSize.height
	scrollView:setContentOffset(cc.p(0, viewSize.height - contentSize.height))
    scrollView:setTouchEnabled(contentSize.height > viewSize.height)
   
	local subConfigs = ThemePage2023Ctl:getSubConfigByMain()

	self.subConfigs = subConfigs
end

function ThemePage2023View:onClickBtnJump(pSender, event)
	local tag = pSender:getTag()
	if tag < 1 or tag > #self.subConfigs then
		return
	end
	local config = self.subConfigs[tag]
	local state,time = ThemePage2023Ctl:getConfigState(config)
	--活动没开始
	local now = getWorldTime()
	if state == 0 then
		--没开始
		LuaController:flyHint("", "", getLang("52247058")) 
	elseif state == 1 then
		self:jumpAct(config)
	else
		--活动结束 
		LuaController:flyHint("", "", getLang("52247059")) 
	end
end
 function ThemePage2023View:jumpAct(config)
	local actId = config.activity_id
	
	--jump = "110,57555"
	if config.gotype then
	   CCCommonUtilsForLua.jumpToTarget(config.gotype,config.gotype_para)
	else
	   ActivityController.getInstance():openActUI(actId)
	end
	LogController:postEventLog("BI_THEMEPAGE2023_HIT_SUBACTIVITY",{actId = actId})
 end
 function ThemePage2023View:setCellUI(v,index)
	local lbTime = self.ui["m_lbTime"..index]
	local state,time = ThemePage2023Ctl:getConfigState(v)
    --活动时间
	local timeDialog = ""
	local color = self.ui["m_lbTime"..index]:getColor()
	if state == 0 then
		--没开始
		timeDialog = "561005"
	elseif state == 1 then
		--进行中
		timeDialog = "561006"
		color = ccc3(0,255,0)
	end
	if time ~= nil  and getTimeStamp() < time then
		utils.attachCDForLabel( lbTime, tonumber(time),{{func = function ()
			  self:refreshIcon(v)
		end}},nil,nil,timeDialog)
	end
    self.ui["m_timeNode"..index]:setVisible(time ~= nil)
	--活动名称
	self.ui["m_lbName"..index]:setString(getLang(v.activity_name))
    --图标spine
	
	local iconAnis = {"","ThemePage2023_fangzi","ThemePage2023_shu",""}
    if not self.iconAni then
		self.iconAni = {}
	end
	if  iconAnis[index] ~= "" and not self.iconAni[index]  then
		local ani = utils.createSpine( iconAnis[index] )
		if ani then
			self.ui["m_nodeIcon"..index]:addChild(ani)
			self.iconAni[index] = ani
		end
	end
	if self.iconAni[index] then
		local iconAniName = not self.isBaitian and "ani1_night" or "ani2_day"
		self.iconAni[index]:setAnimation(0, iconAniName, true)
	end

	--标题spine
	local curTitleSpine = not self.isBaitian and "ThemePage2023_title_wanshang" or "ThemePage2023_title_baitian"
	self.ui["m_sprTitle"..index]:removeAllChildren()
	local ani = utils.createSpine( curTitleSpine )
	if ani then
		ani:setAnimation(0, "animation", true)
		self.ui["m_sprTitle"..index]:addChild(ani)
	end

  
	
end

function ThemePage2023View:refreshUI(tbl)
	local  uid = utils.getSelfUid()
    local ccud_paly_light = uid.."_ccud_paly_light_1"
    local value = cc.UserDefault:getInstance():getIntegerForKey(ccud_paly_light, 0)  
	-- 首次点击王之征程任务气泡后 背景更换成白天
	self.isBaitian =  value >=1
	local iconAniName = not self.isBaitian and "ani1_night" or "ani2_day"
	--领奖鹿
    self.ui.m_btnReward:setEnabled(ThemePage2023Ctl.isSign == false)
	if self.aniLu then
		self.aniLu:setVisible(ThemePage2023Ctl.isSign == false)
	    self.aniLu:setAnimation(0, iconAniName, true)
	end
	--背景
	self.ui.m_nodeBg1:setVisible(self.isBaitian == false)
	self.ui.m_nodeBg2:setVisible(self.isBaitian == true)
	if self.isBaitian then
        self.ui.m_nodeBaitianAni:removeAllChildren()
		local ani = utils.createSpine( "ThemePage2023_yangguang" )
		if ani then
			self.ui.m_nodeBaitianAni:addChild(ani)
			ani:setAnimation(0, "animation", true)
		end
	else
		--雪花
		self:createPar()
	end
    --添加活动图片内容
	if not table.isNilOrEmpty(self.subConfigs) then
		for i,v in ipairs(self.subConfigs) do
			self:setCellUI(v,i)
		end
	end

end
function ThemePage2023View:createPar()
	self.ui.m_nodeXuehua:removeAllChildren()
	local params = {}
    params.tblParticles ={"shuangdan_xue.plist","shuangdan_xuehua.plist"}
    params.tblPositions = {cc.p(0,0),cc.p(0,0)}
    params.isCreateNewParNode = true
    params.scale =1
    local par = createParticlesNode(params)
    self.ui.m_nodeXuehua:addChild(par )
end
function ThemePage2023View:onClickBtnReward()
	self.ui.m_btnReward:setEnabled(false)
	ThemePage2023Ctl:dailyCheckInData(ThemePage2023Ctl:getMainConfig().id)
end
function ThemePage2023View:onEnter( )
	local mainConfig = ThemePage2023Ctl:getMainConfig()
	local name = mainConfig and mainConfig.theme_name
	self:setTitleName(getLang(name))
	ThemePage2023Ctl:dailyCheckIn(mainConfig.id)
	gNotifierCenter:listen("msg_ThemePage2023_refresh", self.refreshUI, self)
end
function ThemePage2023View:onExit( )
	gNotifierCenter:ignore("msg_ThemePage2023_refresh", self.refreshUI, self)
end
return ThemePage2023View