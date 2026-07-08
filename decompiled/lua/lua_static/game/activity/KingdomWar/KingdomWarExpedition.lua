
------国展活动----王国远征-----


local KingdomWarExpedition = class("KingdomWarExpedition", cc.Node)

local default_ccb_ui = "game.activity.KingdomWar.KingdomWarExpedition_ui"
-- if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
-- 	default_ccb_ui = "game.FestivalActivities.KingdomWarExpedition_v2_ui"
-- end
local BattlefieldController = require('game.Battlefield.BattlefieldController')

function KingdomWarExpedition:ctor(actId, ccb_ui)
	dump(ccb_ui, "KingdomWarExpedition:ctor+++")
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	
	self.rwdCtl = require("game.FestivalActivities.FestivalActivitiesRankRwdsCtlr").getInstance()
	self.actId = actId or actId_ShaLuZhiWang
	
end

function KingdomWarExpedition:create(actId, ccb_ui)
	CCLoadSprite:call("loadDynamicResourceByName", "fortress_face")
	local node = KingdomWarExpedition.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function KingdomWarExpedition:initNode( )
   -- self:updateTime()
   --加载资源
    CCLoadSprite:doResourceByCommonIndex(500, true)
    CCLoadSprite:doResourceByCommonIndex(4, true)
    CCLoadSprite:doResourceByCommonIndex(513, true)
	CCLoadSprite:call("doResourceByCommonIndex", 208, true)
    CCLoadSprite:doResourceByCommonIndex(8, true)

   
    -- 170900=在王国远征活动中，各王国互相征战，最具统治力的王国将获得终极奖励
    self.ui.m_noticeLabel:setString(getLang("170900"))
    --self.ui.m_btnGo.setString
     CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGo, getLang("4249717"))

    ---进度条
    

	local father = self.ui.m_leftProSpr:getParent()
	local clipNode = CCClipNode:call("create", father:getContentSize().width, father:getContentSize().height)
	clipNode:setAnchorPoint(cc.p(0, 0))
	father:addChild((clipNode))
	self.ui.m_leftProSpr:removeFromParent()
	clipNode:addChild(self.ui.m_leftProSpr)
	self.m_leftClipNode = clipNode

	father = self.ui.m_rightProSpr:getParent()
	clipNode = CCClipNode:call("create", father:getContentSize().width, father:getContentSize().height)
	clipNode:setAnchorPoint(cc.p(1, 0))
	clipNode:setPositionX(father:getContentSize().width)
	father:addChild((clipNode))
	self.ui.m_rightProSpr:removeFromParent()
	clipNode:addChild(self.ui.m_rightProSpr)
	self.m_rightClipNode = clipNode

    ---请求数据
    FortressController.getInstance():startGetPointData()

    ---王国远征 进度 展示的文本规
    self.ruleDesc = {"650001" , "650002","650002" ,"650002" , "650003","650006","650005","650007","650004"}

  

    --创建 规则说明

	 self.scrollView = cc.ScrollView:create()
	local viewSize = self.ui.m_nodeRule:getContentSize()
	viewSize = CCSize(viewSize.width, viewSize.height)
	self.scrollView:setViewSize(viewSize)
	self.scrollView:setPosition(CCPoint(0,0))
	self.scrollView:setScale(1.0)
	self.scrollView:ignoreAnchorPointForPosition(true)
	self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.scrollView:setClippingToBounds(true)
	self.scrollView:setBounceable(true)
	self.ui.m_nodeRule:addChild(self.scrollView)  

	self.desLabel = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(viewSize.width,0))
	self.desLabel:setColor(cc.c3b(255, 238, 144))
	self.scrollView:addChild(self.desLabel)
    

	
	return true
end
function KingdomWarExpedition:refreshUI( )

  self.ui.m_nodePrepare:setVisible(false)
  self.ui.m_nodeNormal:setVisible(false)

   local countryData = FortressController.getInstance().countryData
   local stage = FortressController.getInstance():getCurStage()

  

	if countryData == nil then
		return
	end

	 Dprint("KingdomWarExpedition-----refreshUI",stage,#countryData,self.ruleDesc[stage+1])


   if(#countryData >=2 and stage > 2 ) then
   	  self:refreshKingNode()   	  
   else
   	  self:refreshPrepareNode()
   end
  
    local viewSize = self.ui.m_nodeRule:getContentSize()
	viewSize = CCSize(viewSize.width, viewSize.height)	
    self.desLabel:setString(getLang(self.ruleDesc[stage+1]))
	self.scrollView:setContentSize(self.desLabel:getContentSize())
	self.scrollView:setContentOffset(cc.p(0, viewSize.height - self.desLabel:getContentSize().height))
    

	
end
---准备阶段
function KingdomWarExpedition:refreshPrepareNode()	

	local stage = FortressController.getInstance():getCurStage()

	

	if stage > 2 then return end

	self.ui.m_nodePrepare:setVisible(true)

	if not self.entry then
		self:update()
		self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
				self:update()
			end, 1.0, false))
	end

		-- 170900=在王国远征活动中，各王国互相征战，最具统治力的王国将获得终极奖励
	self.ui.m_infoLabel1:setString(getLang("170900"))

	self.ui.m_vsNode:setVisible(true)
	self.ui.m_vsLabel:setString("VS")
	

	local countryData = FortressController.getInstance().countryData
	dump(countryData, "countryData")
	if nil ~= countryData and #countryData == 2 then
		self.ui.m_leftLabel:setString(tostring(countryData[1].name or ""))
		self.ui.m_rightLabel:setString(tostring(countryData[2].name or ""))
	end
  

	if #countryData >= 1 then
		self.ui.m_leftLabel:setString(tostring(countryData[1].name or ""))		
	else
		-- 140008=匹配对手中
		self.ui.m_leftLabel:setString(getLang("140008"))
		if stage == 0 then
			-- 170946=未知对手
			self.ui.m_leftLabel:setString(getLang("170946"))
		end
	end
	if #countryData >= 2 then
		self.ui.m_rightLabel:setString(tostring(countryData[2].name or ""))
	else
		self.ui.m_rightLabel:setString(getLang("140008"))
		if stage == 0 then
			-- 170946=未知对手
			self.ui.m_rightLabel:setString(getLang("170946"))
		end
	end

end
---开始阶段
function KingdomWarExpedition:refreshKingNode()
	
	 self.ui.m_nodeNormal:setVisible(true)

	local countryData = FortressController.getInstance().countryData
	if nil == countryData or #countryData ~= 2 then
		return
	end
	dump(countryData, "refreshKingNode------")
	
	-- 添加远征连胜星级
	if CCCommonUtilsForLua:call("isFunOpenByKey", "country_star") then
		local param1 = {num = tonumber(countryData[1].countryStar) or 0,scale = 0.45,parent = self.m_leftCountryStarNode}
		local param2 = {num = tonumber(countryData[2].countryStar) or 0,scale = 0.45,parent = self.m_rightCountryStarNode}
		local starLeft = Drequire("game.fortress.ExpeditionStarNode"):create(param1)
		local starRight = Drequire("game.fortress.ExpeditionStarNode"):create(param2)
	end
	
	self.ui.m_leftBannerNode:removeAllChildren()
	self.ui.m_rightBannerNode:removeAllChildren()
	self.ui.m_leftCountryLabel:setString(tostring(tostring(countryData[1].name or "")))
	self.ui.m_rightCountryLabel:setString(tostring(countryData[2].name or ""))
	self.ui.m_leftNumLabel:setString(CC_ITOA_K(tonumber(countryData[1].score) or 0))
	self.ui.m_rightNumLabel:setString(CC_ITOA_K(tonumber(countryData[2].score) or 0))

	local banner = countryData[1].banner
	if banner == nil or banner == "" then
		banner = "UN"
	end
	banner = banner .. ".png"
	local spr = CCLoadSprite:call("createSprite", banner)
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 94, true)
	self.ui.m_leftBannerNode:addChild(spr)


	local banner = countryData[2].banner
	if banner == nil or banner == "" then
		banner = "UN"
	end
	banner = banner .. ".png"
	local spr = CCLoadSprite:call("createSprite", banner)
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 94, true)
	self.ui.m_rightBannerNode:addChild(spr)

	local max = 1000000000
	local leftnum = tonumber(countryData[1].score) or 0
	local pro = leftnum / max
	pro = math.max(0, pro)
	pro = math.min(1, pro)
	self.m_leftClipNode:setContentSize(cc.size(self.ui.m_leftProSpr:getContentSize().width * self.ui.m_leftProSpr:getScaleX() * pro, self.m_leftClipNode:getContentSize().height))
	self.ui.m_leftProNumLabel:setString(CC_CMDITOA(leftnum))

	rightnum = tonumber(countryData[2].score) or 0
	pro = rightnum / max
	pro = math.max(0, pro)
	pro = math.min(1, pro)
	self.m_rightClipNode:setContentSize(cc.size(self.ui.m_rightProSpr:getContentSize().width * self.ui.m_rightProSpr:getScaleX() * pro, self.m_rightClipNode:getContentSize().height))
	self.ui.m_rightProNumLabel:setString(CC_CMDITOA(rightnum))
	self.ui.m_rightProSpr:setPositionX(self.m_rightClipNode:getContentSize().width)

     
end


function KingdomWarExpedition:onClickGoBtn( ... )
	-- 前往最强王国  活动.  57155---最强王国id

	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if serverType == ServerType.SERVER_DRAGON_BATTLE or serverType == ServerType.SERVER_BATTLE_FIELD
    	 or serverType == ServerType.SERVER_NEUTRAL_LAND or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
    		YesNoDialog:show(getLang("140329"))
    	else
			ActivityController.getInstance():shouActUIById("57155")
    end

end
---倒计时
function KingdomWarExpedition:update(dt)
	Dprint("KingdomWarExpedition:update")

	self.ui.m_timeLabel2:setString("")
	local now = GlobalData:call("getWorldTime")

	local obj = ActivityController:call("getActObj", self.actId)
	local target = obj:getProperty("endTime")
	local left = target - now
	left = math.max(0, left)
	self.ui.m_timeLabel1:setString(format_time(left))



	-- 170102={0}后匹配完成
	-- 170970={0}后开始匹配
	-- 170971={0}后活动开始
	local stage = FortressController.getInstance():getCurStage()
	if stage == 2 then
		self.ui.m_timeLabel2:setString(getLang("170971", ""))
	elseif stage == 0 then
		self.ui.m_timeLabel2:setString(getLang("170970", ""))
	elseif stage == 1 then
		self.ui.m_timeLabel2:setString(getLang("170102", ""))
	end

	local total = self.ui.m_timeLabel1:getContentSize().width + self.ui.m_timeLabel2:getContentSize().width
	self.ui.m_timeLabel1:setPositionX((538.0 - total) * 0.5)
	self.ui.m_timeLabel2:setPositionX(self.ui.m_timeLabel1:getPositionX() + self.ui.m_timeLabel1:getContentSize().width)
	
end




function KingdomWarExpedition:onEnter()
	
      registerScriptObserver(self, self.refreshUI, "msg_fortress_point_data_back")

    	
end

function KingdomWarExpedition:onExit()
 
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
    unregisterScriptObserver(self, "msg_fortress_point_data_back")
   
end

return KingdomWarExpedition
