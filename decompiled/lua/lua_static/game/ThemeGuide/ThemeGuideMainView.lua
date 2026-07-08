 --主题导航 敦煌

 local GO_RESMINE_TYPE = { --3中资源矿 
 GO_RESMINE_TYPE_1 = "1",
 GO_RESMINE_TYPE_2 = "2",
 GO_RESMINE_TYPE_3 = "3",
}

local THEME_MODE = {
 Classic   = 1, -- 基础模式 有左右翻页的
 MinMap   = 2 -- 有缩略图的模式
}


local FOGS_TOUCH_SIZE = {

 ["theme_cover_big"] = {300,200},
 ["theme_cover_mid"] = {250,150},
 ["theme_cover_small"] = {200,150},
}


local Utils = Drequire('game.formationTrain.utils.Utils')
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local  ThemeGuideResController = require("game.ThemeGuide.ThemeGuideResCollection.ThemeGuideResController").getInstance()

local json = require("CommonLib.dkjson")

local ThemeGuideMainView = class("ThemeGuideMainView", function( )
   return PopupBaseView:create()
end)

local  ThemeGuidePageList = {
	["ThemeGuideMainPage1"] = "game.ThemeGuide.ThemeGuideMainPage.ThemeGuideMainPage2",
	["ThemeGuideMainPage2"] = "game.ThemeGuide.ThemeGuideMainPage.ThemeGuideMainPage2",
	["ThemeGuideMainPage3"] = "game.ThemeGuide.ThemeGuideMainPage.ThemeGuideMainPage3",
	["ThemeGuideMainPage4"] = "game.ThemeGuide.ThemeGuideMainPage.ThemeGuideMainPage4",
	["ThemeGuideMainPage5"] = "game.ThemeGuide.ThemeGuideMainPage.ThemeGuideMainPage5",
}
function ThemeGuideMainView:create()
 local view = ThemeGuideMainView.new()
 local _,id = ThemeGuideCtl:getFirstOnPage()


 if not ThemeGuideCtl:loadMainRes(id,1) then
	 return
 end
 utils.getExtendClass( "Template_ui" ):create(view,"ThemeGuideMainView.ccbi",0,nil,true,{"onBtnRight","onBtnLeft","onBtnKingJourney","onBtnMinMap","onControlButtonMoveShip","onBtnDailySign","onBtnOffFireworks"})
 if view:initNode() then return view end
end
function  ThemeGuideMainView:ctor()
self.curPage = 0 --当前页
self.pages = {} --每页的布局
self.pageIcon = {} -- 页的icon

 self.themeMode = THEME_MODE.MinMap
end


function ThemeGuideMainView:isMinMapMode()
 -- body
 return  self.themeMode ==  THEME_MODE.MinMap
end

function ThemeGuideMainView:isClassic()
 -- body
 return  self.themeMode ==  THEME_MODE.Classic
end

function ThemeGuideMainView:updateViewByMode()
	if self:isMinMapMode() then
		-- body
		self.ui.m_arrowRightSpr:setVisible(false)
		self.ui.m_arrowLeftSpr:setVisible(false)
		local minMapState = true
		if self.curConfig.id == ThemeGuideCtl.MainId.zhaiyue or self.curConfig.id == ThemeGuideCtl.MainId.anniversary then
			minMapState = false --小地图不需要 隐藏
		end
		self.ui.m_nodeMinMap:setVisible(minMapState) 
		self.ui.m_pNodeBottom:setVisible(false)
	elseif self:isClassic() then

		self.ui.m_arrowRightSpr:setVisible(true)
		self.ui.m_arrowLeftSpr:setVisible(true)
		self.ui.m_nodeMinMap:setVisible(false)
		self.ui.m_pNodeBottom:setVisible(true)
	end
end

function ThemeGuideMainView:initNode( ) 

	CCLoadSprite:call("loadDynamicResourceByName", "goods_01")
	CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuide_pve_face")
	
	self.ui.m_nodeKing:setVisible(CCCommonUtilsForLua:isFunOpenByKey("theme_guide_king_journey"))

	self.startPageIds = ThemeGuideCtl:getStartPageIds()
	self.mainConfig = ThemeGuideCtl:getMainConfig()
	
	local _,id = ThemeGuideCtl:getFirstOnPage()
	self.curConfig = self.mainConfig[id]

	self.ui.m_nodeDailySign:setVisible(false)
	self.ui.m_lbDailySign:setString(getLang("380005"))
	self:updateOffFireworks()

	self:initNotifier()
	self:registerTouch()
	self:createPicScrollView()
	self:createPageIcon()
	
	self.ui.m_lb1:setString(getLang("684116"))

	self:updateViewByMode()

	self.ui.m_pNodePower:setScale(0)
	self:updatePower()

	local state,time = ThemeGuideCtl:getConfigState(self.curConfig)
	if time ~= nil  and getTimeStamp() < time then
		utils.attachCDForLabel( self.ui.m_lbTime, tonumber(time))
	end
	
	local function touchHandle(eventType, x, y )
		 


		if self.ui.touchLayer:isVisible() and  isTouchInside(self.ui.touchLayer, x, y)  then
			Dprint("touchHandle")
			if eventType == "began" then
				return true
			elseif eventType == "moved" then
			
			else
				
				--return true
			end
		end 
	end
	self.ui.touchLayer:registerScriptTouchHandler(touchHandle)
	self.ui.touchLayer:setTouchEnabled(true)
	self.ui.touchLayer:setSwallowsTouches(true)

	return true
	
end
function ThemeGuideMainView:onControlButtonMoveShip() --移动到战船点
    self:moveToCenter({x = 630,y = 800})
end

function ThemeGuideMainView:moveToCenter(point, moveViewPoint)
	local WinSize = cc.Director:getInstance():getIFWinSize()
	
	local poitArray = nil
	if moveViewPoint then
		-- moveViewPoint="1550;1080;0.8;2350,1080,0.8;1750,845,0.8;1050,610,0.8"
		poitArray =  string.split(moveViewPoint,";")
	end

	if moveViewPoint and #poitArray > 2 then
		self.scrollView:setTouchEnabled(false)

		local startPos = cc.p( WinSize.width/2 - point.x ,WinSize.height/2-point.y)
		self.scrollView:setContentOffset(startPos, false)
		local dTime = tonumber(poitArray[3] or "1")
		local delay0 = cc.DelayTime:create(dTime)

		local function callback1()
			self:scrollMove(poitArray[4])
		end
		local fun1 = cc.CallFunc:create(callback1)
		local dTime1 = tonumber(string.split(poitArray[4],",")[3] or "1")

		local function callback2()
			self:scrollMove(poitArray[5])
		end
		local fun2 = cc.CallFunc:create(callback2)
		local dTime2 = tonumber(string.split(poitArray[5],",")[3] or "1")

		local function callback3()
			self:scrollMove(poitArray[6])
		end
		local fun3 = cc.CallFunc:create(callback3)
		local dTime3 = tonumber(string.split(poitArray[6],",")[3] or "1")

		local function callbackFun()
			self.scrollView:setTouchEnabled(true)
		end
		local funished = cc.CallFunc:create(callbackFun)
		
		local seq = cc.Sequence:create(delay0, fun1, cc.DelayTime:create(dTime1), fun2, cc.DelayTime:create(dTime2), fun3, cc.DelayTime:create(dTime3), funished)
    	self.ui.m_nodeScroll:runAction(seq)
	else
		if self.curConfig.id == ThemeGuideCtl.MainId.anniversary then
			local offsetX = WinSize.width/2 - point.x 
			if offsetX > 0 then offsetX = 0 end
			if offsetX < -860 then offsetX = -860 end
			local offsetY = WinSize.height/2-point.y
			offsetY = math.abs(offsetY) > 30 and 0 or offsetY
			self.scrollView:setContentOffset(cc.p( offsetX , offsetY),point.isMove or true)
		else
			self.scrollView:setContentOffset(cc.p( WinSize.width/2 - point.x ,WinSize.height/2-point.y),point.isMove or true)
		end
		self.scrollView:setTouchEnabled(true)
	end
end 

function ThemeGuideMainView:scrollMove(poitStr)
	local poitArr = string.split(poitStr,",")
	if #poitArr >= 2 then
		local WinSize = cc.Director:getInstance():getIFWinSize()
		local posCenter = {x = tonumber(poitArr[1] or "0"),y = tonumber(poitArr[2] or "0")}
		local pos2 = cc.p( WinSize.width/2 - posCenter.x ,WinSize.height/2-posCenter.y)
		self.scrollView:setContentOffset(pos2, true)
	end
end

function ThemeGuideMainView:powerAction()
	if self.ui.m_pNodePower:isVisible() or ThemeGuideCtl:getThemePower() < 0 then
		-- body
		return 
	end
	self.ui.m_pNodePower:setVisible(true)
	self.ui.m_pNodePower:setScale(0)
    --  self.controller:sendDHBossData(true)
    local action = cc.Sequence:create(cc.ScaleTo:create(0.5,1),cc.CallFunc:create(function ()
		self:updatePower()
    end))
    self.ui.m_pNodePower:runAction(action) 
end
function ThemeGuideMainView:onCleanup()

	
end 
function ThemeGuideMainView:registerTouch(  )
 local function touchHandle(eventType, x, y)
	 if eventType == "began" then
	   return self:onTouchBegan(x, y)
	 end
  end
  self.ui.m_layerPageIcon:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
  self.ui.m_layerPageIcon:registerScriptTouchHandler(touchHandle)
  self.ui.m_layerPageIcon:setTouchEnabled(true)
  self.ui.m_layerPageIcon:setSwallowsTouches(true)
end
function ThemeGuideMainView:onTouchBegan( x,y )
 if  self.ui.m_layerPageIcon:isVisible(true) and touchInside( self.ui.m_layerPageIcon, x, y) then
	 for i,v in ipairs(self.pageIcon) do
		 if touchInside(v[1],x, y) then
			 self:touchPageIcon(i)
			 break
		 end
	 end
	 return true
 end
 return false

end
function ThemeGuideMainView:touchPageIcon(i)
 self:refreshUI(i)
end

function ThemeGuideMainView:updatePower()
	-- body
	if ThemeGuideCtl:getThemePower() < 0 then
		self.ui.m_pNodePower:setVisible(false)
		return
	end
	self.ui.powerTTF:setString(getLang("684349")..": "..ThemeGuideCtl:getThemePower())
	--self.ui.powerTTF:setString(ThemeGuideCtl:getThemePower())
end

function ThemeGuideMainView:createPageIcon()
 --创建icon
 local size = 76
 for i,id in ipairs(self.startPageIds) do
	 local config = self.mainConfig[id]

	 if config.theme_icon then
		local icon = CCLoadSprite:createSprite(config.theme_icon..".png")
		icon:setScale(0.6)
		local iconSelect 
		if CCLoadSprite:call("getSF", config.theme_icon.."_select.png") then
			iconSelect = CCLoadSprite:createSprite(config.theme_icon.."_select.png")
			iconSelect:setScale(0.6)
		end
		
		self.ui.m_layerPageIcon:addChild(icon)
		
		icon:setPosition(ccp(size*(i-1)+ size/2 + 5*(i-1),size/2))
		if iconSelect then
			self.ui.m_layerPageIcon:addChild(iconSelect)
			iconSelect:setVisible(false)
			iconSelect:setPosition(icon:getPosition())
		end
		table.insert(self.pageIcon,{icon,iconSelect})
	end
 end
 local i = ThemeGuideCtl:getFirstOnPage()
 self:touchPageIcon(i)
end
function ThemeGuideMainView:createPicScrollView()
	local scrollView = cc.ScrollView:create()
	local viewSize = self.ui.m_nodeScroll:getContentSize()

	scrollView:setViewSize(viewSize)
	scrollView:setPosition(CCPoint(0,0))
	scrollView:setScale(1.0)
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_BOTH)
	scrollView:setClippingToBounds(true)
	scrollView:setBounceable(false)
	self.ui.m_nodeScroll:addChild(scrollView)
	self.scrollView = scrollView
	
 --tolua.cast(self.scrollView, "cc.ScrollView")
end

function ThemeGuideMainView:setStartView(curConfig,state)
 -- body
 local key = PlayerInfoController:getUid().."_"..curConfig.id
 cc.UserDefault:getInstance():setBoolForKey(key, state) 
 cc.UserDefault:getInstance():flush()
end

function ThemeGuideMainView:getStartView(configId)
 -- body
 local key = PlayerInfoController:getUid().."_"..configId.id
 return cc.UserDefault:getInstance():getBoolForKey(key, false) 
end


function ThemeGuideMainView:setCountdownEnd(mainId,count) --这
	-- body
	local key = PlayerInfoController:getUid().."_CountdownEnd_"..mainId
	cc.UserDefault:getInstance():setIntegerForKey(key, count) 
	cc.UserDefault:getInstance():flush()
   end
   
function ThemeGuideMainView:getCountdownEnd(mainId)
	-- body
	local key = PlayerInfoController:getUid().."_CountdownEnd_"..mainId
	return cc.UserDefault:getInstance():getIntegerForKey(key, 0) 
end


function ThemeGuideMainView:resOpenGuide(data)
       
	
	   if ThemeGuideCtl:getCommonStorage(ThemeGuideCtl.StorageType.ResOpne,"",false) then 

		   return 
	   end 
	  
	  local param = {}

	  param.startGuideID = data.guideId
	  param.buttonName = "190015"
	  param.buttonCallBack = function()
		self.ui.m_nodeAni:removeAllChildren()
		self.ui.m_nodeAni:setVisible(false)
		-- self:moveToCenter(data.pos) --ytlds
		self.ui.touchLayer:setVisible(false)
	  end 
	  self.ui.touchLayer:setVisible(true)
      self:playGuide(param)
	  
	  ThemeGuideCtl:setCommonStorage(ThemeGuideCtl.StorageType.ResOpne,"",true)
end 
function ThemeGuideMainView:playGuide(param)
	--m_nodeAni
    self.ui.m_nodeAni:setVisible(true)
    self.ui.m_nodeAni:removeAllChildren()
	self.juqingNode = Drequire("game.ThemeGuide.ThemeGuideJuqing"):create(self.ui.m_nodeAni:getContentSize())
    self.ui.m_nodeAni:addChild(self.juqingNode)
    --剧情播放是否完毕
   
    self.juqingNode:setPlayAni(param)

	-- {startGuideID = gotype_para[1],lastCallBack=function ()
    --     self:setJuqingLast()
    -- end,endCallBack=function ()
    --     self:setJuqingEnd()
    -- end}
end 

function ThemeGuideMainView:refreshUI(curPage)
	if self.curPage == curPage then
		return
	end
 
	local pageNum = #self.startPageIds 
	self.ui.m_arrowRightSpr:setVisible(curPage < pageNum)
	self.ui.m_arrowLeftSpr:setVisible(curPage > 1)    
	--刷新页面
	local scrollView = self.scrollView
	local curPageId = self.startPageIds[curPage]
	local curConfig = self.mainConfig[curPageId]

	local isNodeKingVis = (curConfig.kings_journey_show and curConfig.kings_journey_show == "1") and true or false
	self.ui.m_nodeKing:setVisible(isNodeKingVis)


	if table.isNilOrEmpty(curConfig) then
		return
	end

 local isPlot = false
 local pagePath = ThemeGuidePageList[curConfig.theme_ccb]
 if not self.pages[curPage] then
	 self.pages[curPage] = Drequire(pagePath):create(curConfig)
	 scrollView:addChild(self.pages[curPage])
	 --是有有倒计时弹窗
	 local countdownEnd  = {}
	 local downEndNum = 0
	 if curConfig.countdown_end then 

		countdownEnd = string.split(curConfig.countdown_end,"|")
		downEndNum = self:getCountdownEnd(curConfig.id)
     end
	 
	 if curConfig.countdown and ThemeGuideCtl:getTime(curConfig.countdown) > getTimeStamp() then
		 local function playEnd()
			 ThemeGuideCtl:showCountDown({endTime = ThemeGuideCtl:getTime(curConfig.countdown),name = curConfig.theme_name,desc = curConfig.theme_desc})
		 end
		 --延时弹出倒计时
		 isPlot = true
		 runTimeDelayFunc(self, playEnd, 0.1)
	 elseif curConfig.countdown_end and tonumber(downEndNum) < tonumber(countdownEnd[2]) and  ThemeGuideCtl:getTime(countdownEnd[1]) < getTimeStamp() then
		 local function playEnd()
			 self:setCountdownEnd(curConfig.id,tonumber(downEndNum)+1)
			 ThemeGuideCtl:showCountDown({endTime = ThemeGuideCtl:getTime(curConfig.countdown_end),name = curConfig.theme_name,desc = curConfig.theme_desc_end or ""})
		 end
		 --延时弹出倒计时
		 isPlot = true
		 runTimeDelayFunc(self, playEnd, 0.1)
	 else 
	 -- 
	   if curConfig.enter_plot  and  (not self:getStartView(curConfig))  then
		 -- body
		 local function playEnd()
			
			 local view = Drequire("game.ThemeGuide.ThemeGuideStartView"):create(curConfig)
			 PopupViewController:addPopupView(view)
			 
			 self:setStartView(curConfig, true)
		 end
		 --延时弹出倒计时
		 runTimeDelayFunc(self, playEnd, 0.1)
	   end
		 
	 end
 end

	if self.pages[curPage] then
		self.pages[curPage]:setVisible(true)
	end
	if self.pages[self.curPage] then
		self.pages[self.curPage]:setVisible(false)
	end
	local contentSize = self.pages[curPage]:getContentSize()
	scrollView:setContentSize(contentSize)
	local viewSize = self.ui.m_nodeScroll:getContentSize()
	local WinSize = cc.Director:getInstance():getIFWinSize()
	
	local  viewPoint = {x = contentSize.width/2,y = WinSize.height -  contentSize.height}
    
	if curConfig.moveViewPoint and  curConfig.moveViewPoint~="" then 
		local poitArray =  string.split(curConfig.moveViewPoint,";")
		viewPoint.x = tonumber(poitArray[1] or "0")
		viewPoint.y = tonumber(poitArray[2] or "0")
	end 
	
	local touchState = true
	if ( not isPlot) and curConfig.enter_plot and (not self:getStartView(curConfig)) then 
		scrollView:setContentOffset(cc.p(0 ,WinSize.height/2-viewPoint.y))
	else 
		if curConfig.moveViewPoint and  curConfig.moveViewPoint~="" then
			local preViewPointStr = cc.UserDefault:getInstance():getStringForKey("ThemeGuide_Dh2_preVP", "{}")
			local preViewPoint = utils.jsonDecode(preViewPointStr) or {}
			if curConfig.id == ThemeGuideCtl.MainId.dunhuang2 then
				if not table.isNilOrEmpty(preViewPoint) then
					self.scrollView:setContentOffset(cc.p(preViewPoint.x, preViewPoint.y))
				else
					touchState = false
					self:moveToCenter(viewPoint, curConfig.moveViewPoint)
				end
			elseif curConfig.id == ThemeGuideCtl.MainId.anniversary then
				touchState = false
                local moveToIconPos = nil
				local backData = {}

                -- 活动开启提示
                local subConfigs = ThemeGuideCtl:getSubConfigByMain(curConfig.id)
				local page = self.pages[curPage]
				for index = 1, 7 do
					for k,v in pairs(subConfigs) do 
						if not moveToIconPos and index == tonumber(v.position)  and ThemeGuideCtl:isOpenSubing(v)  and ThemeGuideCtl:getCommonStorage("FisrtThemeGuideMoveToIcon",v.id,false) == false then--
							local px,py = page.ui["m_node"..v.position]:getPosition()
							moveToIconPos = {x=px, y=py}
							backData.subConfigId = v.id
							if string.isNilOrEmpty(v.sub_info) == false and page.ui["m_btnReplay"..v.position] and ThemeGuideCtl:getCommonStorage(ThemeGuideCtl.StorageType.ResOpne,v.sub_info,false) == false then
								-- guide
								backData.guideId =  v.sub_info
								backData.replay =  false 
								backData.cbFun = function()
									page:updateReplayByIdx(v.position)
									gNotifierCenter:trigger("autoReqCoverUnlock", backData.subConfigId)
								end 
							end
							break
						end 
					end
				end
                
                if moveToIconPos then
                    viewPoint.x = moveToIconPos.x
                    viewPoint.y = moveToIconPos.y
                    self:moveToCenter(viewPoint)
					ThemeGuideCtl:setCommonStorage("FisrtThemeGuideMoveToIcon",backData.subConfigId,true)
					local cbFunc = cc.CallFunc:create(function ()
						if string.isNilOrEmpty(backData.guideId) == false then 
							self:anniversaryOpenGuide(backData)
						else
							gNotifierCenter:trigger("autoReqCoverUnlock", backData.subConfigId)
						end
					end)
					local seq = cc.Sequence:create(cc.DelayTime:create(1), cbFunc)
					self:runAction(seq)
                else
                    if not table.isNilOrEmpty(preViewPoint) then
						self.scrollView:setContentOffset(cc.p(preViewPoint.x, preViewPoint.y))
					else
						touchState = false
						self:moveToCenter(viewPoint, curConfig.moveViewPoint)
					end
                end
			else
				self:moveToCenter(viewPoint, curConfig.moveViewPoint)
			end
			
		else
			-- zhaiyue
			--scrollView:setContentOffset(ccp(0,-viewPoint.y))
			scrollView:setContentOffset(ccp(0,viewPoint.y),false)
		end 
	end 
	
	if touchState then
		scrollView:setTouchEnabled(contentSize.height > viewSize.height)
	end
	--刷新页icon选中状态


	local pageIcon = self.pageIcon[curPage]
	if pageIcon then 
		local pageId = self.startPageIds[curPage]
		local config = self.mainConfig[pageId]
		local x,y = pageIcon[1]:getPosition()
		self.ui.m_btnSelect:setPosition(ccp(x,y))
		local lastIcon =  self.pageIcon[self.curPage]
		if lastIcon and lastIcon[2]  then
			lastIcon[2]:setVisible(false)
		end
		if pageIcon[2]  then
			pageIcon[2]:setVisible(true)
		end
	end 
	local  name = string.split(curConfig.theme_name,"|")
	self.ui.m_lbDesc:setString(getLang(name[1]))
	self.curPage = curPage
end
function ThemeGuideMainView:onBtnRight()
 local curPage = math.min(self.curPage + 1,#self.startPageIds)
 self:refreshUI(curPage)
 
end
function ThemeGuideMainView:onBtnLeft()
 local curPage = math.max(self.curPage - 1,1)
 self:refreshUI(curPage)
end
function ThemeGuideMainView:onBtnKingJourney()
 local view = Drequire("game.ThemeGuide.JourneyOfKingView"):create()
 PopupViewController:addPopupInView(view)
 LogController:postEventLog("BI_DUN_HUANG_CLICK_KING_JOURNEY")
end
-- 周年庆每日签到
function ThemeGuideMainView:updateDailySign(state)
	if self.curConfig.id ~= ThemeGuideCtl.MainId.anniversary then 
		return
	end
	local hasSign = state.hasSign
	self.ui.m_nodeDailySign:setVisible(hasSign ~= "1")
	self.ui.m_redPointDailySign:setVisible(ThemeGuideCtl:getDailySignRed())
end 
-- 每日签到-领取
function ThemeGuideMainView:onBtnDailySign()
	if not ThemeGuideCtl:getDailySignRed() then
		return  
    end 
    ThemeGuideCtl:dailyCheckInData(self.curConfig.id)
end
-- 关闭烟花
function ThemeGuideMainView:onBtnOffFireworks()
	local offFireworks = cc.UserDefault:getInstance():getBoolForKey("OFF_FIREWORKS")
	cc.UserDefault:getInstance():setBoolForKey("OFF_FIREWORKS", not offFireworks)
	local tip = offFireworks and getLang("52575482") or getLang("52575481")
	LuaController:flyHint("", "", tip)
	self:updateOffFireworks()
end

function ThemeGuideMainView:moveToRes()
	self:moveToCenter({x = 630,y = 800})
end

function ThemeGuideMainView:onEnter( )
	-- 活动标题
	local _,id = ThemeGuideCtl:getFirstOnPage()
	local name = string.split(self.curConfig.activity_name,"|")
	self:setTitleName(getLang(name[2]))
	-- 
	self:updatePower()
	self.ui.m_redPoint:setVisible(ThemeGuideCtl:getKingsJourneyRed())
	
	gNotifierCenter:listen("ThemeGuidePowerView", self.powerAction, self) 
    --
	gNotifierCenter:listen("msg_resOpen_guide", self.resOpenGuide, self) -- 矿点解锁动画 
	gNotifierCenter:listen("msg_anniversaryOpenGuide_guide", self.anniversaryOpenGuide, self) -- 周年庆动画 

	if CCCommonUtilsForLua:isFunOpenByKey("theme_guide_daily_sign_open") then 
		gNotifierCenter:listen("MSG_UPDATE_DAILY_SIGN", self.updateDailySign, self) 
	end 
end

function ThemeGuideMainView:initNotifier()
	gNotifierCenter:listen("MSG_PAGEVIEW_MOVE", self.pageViewMove, self)
	gNotifierCenter:listen("MSG_PAGEVIEW_MOVE_TO_CENTER", self.moveToCenter, self)
	gNotifierCenter:listen("theme_jump_res", self.moveToRes, self) 

	
end 
function ThemeGuideMainView:onExit( )
	--刷新总入口icon小红点
	ThemeGuideCtl:getEvent('ThemeGuideCtl_refresh'):emit()
	gNotifierCenter:ignore("ThemeGuidePowerView", self.powerAction, self)
	gNotifierCenter:ignore("msg_resOpen_guide", self.resOpenGuide, self)
	gNotifierCenter:ignore("msg_anniversaryOpenGuide_guide", self.anniversaryOpenGuide, self) -- 周年庆动画 
	self:saveViewPos()

	if CCCommonUtilsForLua:isFunOpenByKey("theme_guide_daily_sign_open") then 
		gNotifierCenter:ignore("MSG_UPDATE_DAILY_SIGN", self.updateDailySign, self) 
    end 
end

function ThemeGuideMainView:onCleanup()
 -- body
	gNotifierCenter:ignore("MSG_PAGEVIEW_MOVE", self.pageViewMove, self)
	gNotifierCenter:ignore("MSG_PAGEVIEW_MOVE_TO_CENTER", self.moveToCenter, self)
	gNotifierCenter:ignore("theme_jump_res", self.moveToRes, self)
 
end
function ThemeGuideMainView:pageViewMoveRes(tbl)
	-- 将屏幕上坐标移动到 左上位置
	local  subConfig = ThemeGuideCtl :getSubConfigById(tbl)
	ThemeGuideResController:openResView({x = 0,y = 0},subConfig.id)
end
function ThemeGuideMainView:pageViewMove(tbl)

 local  curpage = self.curPage and self.curPage or 1

 local  page =  self.pages[curpage]

 local px =   page.ui.m_pLayerMap:getContentSize().width * tbl.sx 
 local py =   page.ui.m_pLayerMap:getContentSize().height * tbl.sy
   --self.scrollView:setContentOffset(cc.p(dx,dy),true)
   self:moveToCenter({x = px,y = py})
end

function ThemeGuideMainView:onBtnMinMap()
 -- body
 local  curpage = self.curPage and self.curPage or 1
 local  page =  self.pages[curpage]

 local  offsetVec2 =     self.scrollView:getContentOffset()
 local  m_mapWidth = page.ui.m_pLayerMap:getContentSize().width
 local  m_mapHeight = page.ui.m_pLayerMap:getContentSize().height
  
 local  offestScaleX = math.abs(offsetVec2.x) / m_mapWidth
 local  offestScaleY = math.abs(offsetVec2.y) / m_mapHeight


 local curPageId = self.startPageIds[curpage]
 local view = Drequire("game.ThemeGuide.ThemeGuideMinMap"):create({x = offestScaleX,y = offestScaleY},curPageId)
 PopupViewController:addPopupView(view)
end

-- 保存上次停留位置
function ThemeGuideMainView:saveViewPos()
	local offsetVec2 = self.scrollView:getContentOffset()
	local prePosTbl = {x = offsetVec2.x, y = offsetVec2.y}
	cc.UserDefault:getInstance():setStringForKey("ThemeGuide_Dh2_preVP", json.encode(prePosTbl))
end

function ThemeGuideMainView:anniversaryOpenGuide(data)
	local replay = data.replay
	if replay == false and ThemeGuideCtl:getCommonStorage(ThemeGuideCtl.StorageType.ResOpne,data.guideId,false) then 
		return 
	end 
   
	local param = {}
	param.startGuideID = data.guideId
	param.buttonName = "190015"
	param.buttonCallBack = function()
		self.ui.m_nodeAni:removeAllChildren()
		self.ui.m_nodeAni:setVisible(false)
		self.ui.touchLayer:setVisible(false)
		if data.cbFun then 
			data.cbFun()
		end
	end 
	self.ui.touchLayer:setVisible(true)
	self:playGuide(param)
   
   	ThemeGuideCtl:setCommonStorage(ThemeGuideCtl.StorageType.ResOpne,data.guideId,true)
end 

function ThemeGuideMainView:updateOffFireworks()
	local showState = false
	if self.curConfig.id == ThemeGuideCtl.MainId.anniversary then
		local subConfigs = ThemeGuideCtl:getSubConfigByMain(self.curConfig.id)
		for k,v in pairs(subConfigs) do 
			if v.position == "3" and ThemeGuideCtl:isOpenSubing(v) then
				showState = true
				break
			end 
		end
	end
	-- 默认关闭
	local offFireworks = cc.UserDefault:getInstance():getBoolForKey("OFF_FIREWORKS")
	self.ui.m_lbOffFireworks:setString(offFireworks and getLang("52575483") or getLang("52575424"))
	self.ui.m_nodeOffFireworks:setVisible(showState)
end

return ThemeGuideMainView