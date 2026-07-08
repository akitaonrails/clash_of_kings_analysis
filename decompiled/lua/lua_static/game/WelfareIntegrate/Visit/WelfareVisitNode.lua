-- @Author: yanwei
-- @Date: 2022-04-15 15:23:39
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-04-15 15:23:39
-- 拜访活动
local FestivalActivitiesVisitNode = Drequire('game.FestivalActivities.FestivalActivitiesVisitNode')
local WelfareVisitNode = class("WelfareVisitNode", FestivalActivitiesVisitNode)

function WelfareVisitNode:create(actId, viewSize)

     
	local node = WelfareVisitNode.new(actId, viewSize)
	if node:initNode() then return node end
end

function WelfareVisitNode:ctor(actId, viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "halloween_candy1_face")
    local ccb_ui = "game.WelfareIntegrate.Visit.WelfareVisitNode_ui"
    Drequire(ccb_ui):create(self, 0, viewSize)
	self.actId = actId
	self:initBase()
	self:updateUI()
	self:reqData()
    self:initBaseLocal()
end

function WelfareVisitNode:initNode()
    -- override
    FestivalActivitiesVisitNode.initNode(self)
    self:initEndTime()
    return true
end

function WelfareVisitNode:changeMonsterInfo(monsterId)
	local flag = true
	if monsterId and monsterId ~= "" then
		local monsterInfo = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
		local monsterInfoTbl = string.split(monsterInfo, "|")
		for i = 0, #(monsterInfoTbl or {}) do
			local monsterTbl = string.split(monsterInfoTbl[i], ";")
			if #(monsterTbl or {}) >= 4 and monsterTbl[1] == monsterId then
				flag = false
				self.bgPic = monsterTbl[2]
				self.tipsDialogs = {monsterTbl[3], monsterTbl[4]}
			end
		end
	end
	if flag then
		self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
		self.tipsDialogs = splitString(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc"), "|")
	end
    self.bgPic = self.bgPic..'_big'
	self:changeBg()
end
function WelfareVisitNode:initBaseLocal()

    local baseString = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para4")
    if not baseString then
        -- body
        return 
    end
     
     
    local  viewheight = self.ui.m_pLayer:getContentSize().height
    local  viewhWitdh= self.ui.m_pLayer:getContentSize().width
    local baseArray =  splitString(baseString, "|")
     
    if baseArray[1] and baseArray[1] ~= "" then
        -- body
        local bgSprite = CCLoadSprite:createSprite(baseArray[1]..".png")
        if bgSprite then      
            local  bgSpriteheight = bgSprite:getContentSize().height
            local  bgSpritehWitdh= bgSprite:getContentSize().width
            local  offest =   (bgSpriteheight - viewheight)/2
            bgSprite:setAnchorPoint(cc.p(0.5,1))
            --bgSprite:setPosition(cc.p(0,-offest/2-5))
            self.ui.m_Sprite_backNode:addChild(bgSprite)
            
        end
    end

    if baseArray[2] and baseArray[2] ~= "" then
      local bgSprite = CCLoadSprite:call("createScale9Sprite", baseArray[2]..".png")

        if bgSprite then
            bgSprite:setInsetBottom(1)
	        bgSprite:setInsetLeft(1)
	        bgSprite:setInsetRight(1)
	        bgSprite:setInsetTop(1)

            local width = self.ui.m_reward_back:getContentSize().width 
            local height = self.ui.m_reward_back:getContentSize().height 

            bgSprite:setContentSize(cc.size(width,height))
            self.ui.m_reward_backNode:addChild(bgSprite)
            self.ui.m_reward_back:setVisible(false)
        end
    end
    

    if baseArray[3] and baseArray[3] ~= "" then
        -- body          
        local lineNode1 = CCLoadSprite:createSprite(baseArray[3]..".png")
        if lineNode1 then
            local  bgSpriteheight = lineNode1:getContentSize().height
            local  bgSpritehWitdh= lineNode1:getContentSize().width
            local  offest =   (bgSpriteheight - viewheight)/2
             lineNode1:setAnchorPoint(cc.p(0,0.5))
             lineNode1:setPosition(cc.p(0,-offest/2-5))
            self.ui.m_line_left:addChild(lineNode1)
          
        end


        local lineNode2 = CCLoadSprite:createSprite(baseArray[3]..".png")
        if lineNode2 then
            local  bgSpriteheight = lineNode2:getContentSize().height
            local  bgSpritehWitdh= lineNode2:getContentSize().width
            local  offest =   (bgSpriteheight - viewheight)/2
             lineNode2:setFlipX(true)
             lineNode2:setAnchorPoint(cc.p(1,0.5))
            self.ui.m_line_right:addChild(lineNode2)
          
        end
    end 
   --  m_pNodeBottom
   
    
   
end
function WelfareVisitNode:changeBg()
	self.ui.m_bgNode:removeAllChildren()
	local bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
    -- 适配，更改锚点
    bg:setAnchorPoint(cc.p(0.5, 1))
	bg:setScale(1)
	if self.bgPic and self.bgPic ~= "" then
		local frame = CCLoadSprite:call("getSF", self.bgPic .. ".png")
		if frame then
           
			bg:setScale(1)
			bg:setSpriteFrame(frame)
		end
	end

    local makeHeight = self.ui.m_pNodeBottom:getPositionY()   --神鹿奖励框大屏幕调整
    local dy =  makeHeight
    local bgSpriteheight = bg:getContentSize().height
    -- Dprint("!!!dy = ",dy)
    -- Dprint("!!!m_bgNode = ",self.ui.m_bgNode:getPositionY())
    -- Dprint("!!!bgSpriteheight = ",bgSpriteheight)

     local dy =  self.ui.m_bgNode:getPositionY() - bgSpriteheight
   if  dy   > 280 then
        -- body
        self.ui.m_pNodeBottom:setPositionY(dy-287)
    end

	self.ui.m_bgNode:addChild(bg)
end

function WelfareVisitNode:initEndTime()
    -- 结束时间
    --lefttime
    local startTime = 0
    local endTime = 0
	local act = ActivityController:call("getInstance"):call("getActObj", tostring(self.actId))
	if act then
		startTime = act:getProperty("startTime")
		endTime = act:getProperty("endTime")
	end
    self.m_startTime = startTime
    self.m_endTime = endTime
    local now = getWorldTime()
	if self.m_startTime <= now and now < self.m_endTime then -- 进行中
        self:updateEndTime(0)
        self.entryEnd = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:updateEndTime(dt)
        end, 1, false))
    elseif self.m_startTime < self.m_endTime and self.m_endTime <= now then -- 已结束
        self.ui.m_lblTime:setString(getLang("4249604"))
    else -- 未开始或者没有数据
        local langId = "4249603"
        self.ui.m_lblTime:setString(getLang(langId))
    end
end

function WelfareVisitNode:updateEndTime(dt)
    local now = getWorldTime()
    local leftTime = self.m_endTime - now
    if leftTime>=0 then -- 进行中
        leftTime = math.max(leftTime, 0)
        self.ui.m_lblTime:setString(getLang('41576279', CC_SECTOA(leftTime)))
    else
        -- refresh
        if self.entryEnd then
            self:getScheduler():unscheduleScriptEntry(self.entryEnd)
            self.entryEnd = nil
        end
        CCSafeNotificationCenter:postNotification("WelfareIntegrateMainView:initHeadTableView")
    end
end

function WelfareVisitNode:onExit()
    --继承
    FestivalActivitiesVisitNode.onExit(self)
    if self.entryEnd then
        self:getScheduler():unscheduleScriptEntry(self.entryEnd)
        self.entryEnd = nil
    end
end

return WelfareVisitNode