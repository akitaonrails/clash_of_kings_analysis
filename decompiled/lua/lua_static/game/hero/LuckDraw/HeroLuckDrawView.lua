--[[ 
	英雄抽卡：视图类
	2017.12.11	Awen
 ]]
local HeroManager = require("game.hero.HeroManager")

local HeroLuckDrawView = class("HeroLuckDrawView", function()
    return PopupBaseView:create()
end)
HeroLuckDrawView.__index = HeroLuckDrawView

local LuaAdController = require("game.controller.LuaAdController").getInstance()
------------------------------------------ HeroLuckDrawView：主界面 Start --------------------------------------------
function HeroLuckDrawView:create()
	local view = HeroLuckDrawView.new()
	Drequire("game.hero.LuckDraw.HeroLuckDrawView_ui"):create(view, 0)

	if view:initView() == false then
		return nil
	end
  	return view
end

function HeroLuckDrawView:initView()
    if FunOpenController:isUnlock("fun_hero", true) == false then
        return false
    end
	Dprint("HeroLuckDrawView:initView")
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", "hero_luckdraw_face")
	CCLoadSprite:call("loadDynamicResourceByName", "hero_recruitrank_face")
	CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")

	self.normalOwnCount = 0
	self.seniorOwnCount = 0

    self.ui.m_normalPoolLabel:setString(getLang("169941"))	--奖池预览
	self.ui.m_normalLabel:setString(getLang("169932"))		--普通招募
    self.ui.m_normal1Title:setString(getLang("169934"))		--招募1次
    self.ui.m_normal1Free:setString(getLang("103672"))		--免费
    self.ui.m_normal10Title:setString(getLang("169935"))	--招募10次

    self.ui.m_seniorPoolLabel:setString(getLang("169941"))	--奖池预览
	self.ui.m_seniorLabel:setString(getLang("169933"))		--高级招募
    self.ui.m_senior1Title:setString(getLang("169934"))		--招募1次
    self.ui.m_senior1Free:setString(getLang("103672"))		--免费
    self.ui.m_senior10Title:setString(getLang("169935"))	--招募10次

    -- 底部描述
    self.ui.m_desc:setString(getLang("169939"))		-- 招募获得英雄经验道具，赠送英雄招募卡和英雄
    self.updateTimeList = {}

 --    local param = {
 --    	{scale=0.7,x_offset=-200,y_offset=0},
 --    	{scale=0.7,x_offset=200,y_offset=0},
 --    	{scale=0.7,x_offset=-100,y_offset=0},
 --    	{scale=0.7,x_offset=100,y_offset=0},
 --    	{scale=0.6,x_offset=0,y_offset=0},
	-- }

	local deafultBgs = {}

    -- 获取配置的显示英雄列表
    local uiShowNormal = HeroLuckDrawController:getUiShowData(HeroLuckDrawController.TYPE_NORMAL)
    local normalMidX = self.ui.m_normalBg:getContentSize().width / 2
    if uiShowNormal then
    	local spr,is_default = getSafeSprite("normal_bg2.png","activity_ad_beiyong.png")
    	-- CCLoadSprite:createSprite("normal_bg2.png")
    	if spr then
    		spr:setPositionX(normalMidX)
    		spr:setAnchorPoint(cc.p(0.5, 0))
    		local sizeSpr = spr:getContentSize()
    		local sizeNode = self.ui.m_normalBg:getContentSize()
    		local scale = math.min(sizeNode.width / sizeSpr.width, (sizeNode.height+15) / sizeSpr.height)
    		spr:setScale(scale)
    		self.ui.m_normalBg:addChild(spr)
    		if is_default then
    			table.insert(deafultBgs,spr)
    		end
    	end

    	dump(uiShowNormal,"uiShowNormal")
    	for i=1,#uiShowNormal do
    		local v = uiShowNormal[i]
    		-- local bodyPic = CCCommonUtilsForLua:getPropById(v.item_id, "body")
    		-- local pic_path = CCCommonUtilsForLua:getPropById(v.item_id, "pic_body")
      --   	CCLoadSprite:call("loadDynamicResourceByName", pic_path)
    		-- -- CCLoadSprite:call("loadDynamicResourceByName", bodyPic)
    		-- local bodyName = bodyPic..'.png'
    		-- Dprint('HeroLuckDrawView:initView bodyName',bodyName)

    		local spriteHero = HeroManager.createHeroBody(v.item_id, 0, false) --or getSafeSprite("civilization_hero_china.png","civilization_hero_china.png")
    		if spriteHero then
    			local spr = spriteHero --CCLoadSprite:createSprite(bodyName)
    			if spr then
    				-- Dprint('HeroLuckDrawView:initView',bodyName)
    				local scale = tonumber(v.scale) or 1
    				local x_offset = tonumber(v.x_offset) or 0
    				local y_offset = tonumber(v.y_offset) or 0
    				local alpha = tonumber(v.alpha) or 1
    				-- scale = param[i].scale
    				-- x_offset = param[i].x_offset
    				-- y_offset = param[i].y_offset

    				spr:setScale(scale)
    				spr:setAnchorPoint(cc.p(0.5, 0))
    				spr:setOpacity(255 * alpha)
    				spr:setPosition(cc.p(normalMidX + x_offset, y_offset))
    				self.ui.m_normalBg:addChild(spr)
    			end
    		end
    	end
    else
	    -- 替换动态资源中的图
    	local spr,is_default = getSafeSprite("normal_bg.png","activity_ad_beiyong.png")
    	if spr then
    		spr:setPositionX(normalMidX)
    		spr:setAnchorPoint(cc.p(0.5, 0))
    		local sizeSpr = spr:getContentSize()
    		local sizeNode = self.ui.m_normalBg:getContentSize()
    		local scale = math.min(sizeNode.width / sizeSpr.width, (sizeNode.height+15) / sizeSpr.height)
    		spr:setScale(scale)
    		self.ui.m_normalBg:addChild(spr)
    		if is_default then
    			table.insert(deafultBgs,spr)
    		end
    	end
	end

	local uiShowSenior = HeroLuckDrawController:getUiShowData(HeroLuckDrawController.TYPE_SENIOR)
	local seniorMidX = self.ui.m_seniorBg:getContentSize().width / 2
    if uiShowSenior then
		-- local frameSeniorBg = CCLoadSprite:call("getSF", "senior_bg2.png")
	 --    if frameSeniorBg then
	    	local spr,is_default = getSafeSprite("senior_bg2.png","activity_ad_beiyong.png")
	    	-- CCLoadSprite:createSprite("senior_bg2.png")
	    	if spr then
	    		spr:setPositionX(seniorMidX)
	    		spr:setAnchorPoint(cc.p(0.5, 0))
	    		local sizeSpr = spr:getContentSize()
	    		local sizeNode = self.ui.m_normalBg:getContentSize()
	    		local scale = math.min(sizeNode.width / sizeSpr.width, (sizeNode.height+15) / sizeSpr.height)
	    		spr:setScale(scale)
	    		self.ui.m_seniorBg:addChild(spr)
	    		if is_default then
	    			table.insert(deafultBgs,spr)
	    		end
	    	end
	    -- end
    	for i=1,#uiShowSenior do
    		local v = uiShowSenior[i]
    		-- local bodyPic = CCCommonUtilsForLua:getPropById(v.item_id, "body")
    		-- local pic_path = CCCommonUtilsForLua:getPropById(v.item_id, "pic_body")
      --   	CCLoadSprite:call("loadDynamicResourceByName", pic_path)
    		-- -- CCLoadSprite:call("loadDynamicResourceByName", bodyPic)
    		-- local bodyName = bodyPic..'.png'

    		local spriteHero = HeroManager.createHeroBody(v.item_id, 0, false)
    		if spriteHero then
    			local spr = spriteHero --CCLoadSprite:createSprite(bodyName)
    			if spr then
     				local scale = tonumber(v.scale) or 1
    				local x_offset = tonumber(v.x_offset) or 0
    				local y_offset = tonumber(v.y_offset) or 0
    				local alpha = tonumber(v.alpha) or 1
    				-- scale = param[i].scale
    				-- x_offset = param[i].x_offset
    				-- y_offset = param[i].y_offset

    				spr:setScale(scale)
    				spr:setAnchorPoint(cc.p(0.5, 0))
    				spr:setOpacity(255 * alpha)
    				spr:setPosition(cc.p(seniorMidX + x_offset, y_offset))
    				self.ui.m_seniorBg:addChild(spr)
    			end
    		end
    	end
    else
		-- local frameSeniorBg = CCLoadSprite:call("getSF", "senior_bg.png")
	 --    if frameSeniorBg then
	    	local spr = getSafeSprite("senior_bg.png","activity_ad_beiyong.png")
	    	-- CCLoadSprite:createSprite("senior_bg.png")
	    	if spr then
	    		spr:setPositionX(seniorMidX)
	    		spr:setAnchorPoint(cc.p(0.5, 0))
	    		local sizeSpr = spr:getContentSize()
	    		local sizeNode = self.ui.m_normalBg:getContentSize()
	    		local scale = math.min(sizeNode.width / sizeSpr.width, (sizeNode.height+15) / sizeSpr.height)
	    		spr:setScale(scale)
	    		self.ui.m_seniorBg:addChild(spr)
	    		if is_default then
	    			table.insert(deafultBgs,spr)
	    		end
	    	end
	    -- end
	end
	if #deafultBgs > 0 then
        local apply_scale = 1.28
        for i,ts in ipairs(deafultBgs) do
            local ts_height = ts:getContentSize().height
            ts:setPositionY(ts:getPositionY() - (ts_height/2 * (apply_scale - 1)))
            ts:setScale(apply_scale)
        end
	end

	local frame = CCLoadSprite:call("getSF", "reward_pool.png") and "reward_pool.png" or "c7_heroDefault.png"
	CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_normalRewardPool, frame)
	CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_seniorRewardPool, frame)

	local heroBuffOn = CCCommonUtilsForLua:isFunOpenByKey('hero_buff')
	local heroPointsRankOn = CCCommonUtilsForLua:isFunOpenByKey('general_rank')
    Dprint('heroBuffOn is'..(heroBuffOn and 1 or 0))
    self.ui.m_nodeInfo1Buff:setVisible(heroBuffOn)
    self.ui.m_nodeInfo2Buff:setVisible(heroBuffOn)
    self.ui.m_nodeHeroList:setVisible(heroBuffOn)
    self.ui.m_nodeInfo1:setVisible(not heroBuffOn)
	self.ui.m_nodeInfo2:setVisible(not heroBuffOn)
	self.ui.m_nodeHeroPointsRank:setVisible(heroPointsRankOn)
    if heroBuffOn then
    	self.ui.m_labelHeroList:setString(getLang('169601'))	--169601=英雄殿堂
    	local picFrame = CCLoadSprite:call("getSF", "icon_shop_manual.png") or CCLoadSprite:call("getSF", "crown_icon.png")
    	if picFrame then
    		self.ui.m_iconHeroList:setSpriteFrame(picFrame)
    	end
	end
	if heroPointsRankOn then
    	self.ui.m_labelHeroPointsRank:setString(getLang('660001'))	--660001=招募之神
    	local picFrame = CCLoadSprite:call("getSF", "icon_heroRecruit.png") or CCLoadSprite:call("getSF", "crown_icon.png")
    	if picFrame then
    		self.ui.m_iconHeroPointsRank:setSpriteFrame(picFrame)
    	end
    end

	--英雄试炼
	require("game.HeroBP.HeroBPController").getInstance():createIcon(self.ui.m_nodeHeroBP)
	
	self:refreshView()

	-- 初始化广告
	self.ui.m_nodeAdNormal:setVisible(false)
	self.ui.m_nodeAdSenior:setVisible(false)
    LuaAdController:initAd(AD_TYPE.HERO_DRAW_NORMAL)    
    LuaAdController:initAd(AD_TYPE.HERO_DRAW_SENIOR)
	LuaAdController:getData({AD_TYPE.HERO_DRAW_NORMAL,AD_TYPE.HERO_DRAW_SENIOR})
    return true
end

-- 刷新界面
function HeroLuckDrawView:refreshView()
	local now = GlobalData:call("getTimeStamp")
	Dprint("HeroLuckDrawView:refreshView now="..now..' | '..HeroLuckDrawController.v_normalFreeTime)

	-- 普通招募
	if HeroLuckDrawController.v_normalTotalCount > 0 then	-- 当总次数大于0，才显示剩余次数
    	self.ui.m_normalRemain:setString(getLang("169942")..tostring(HeroLuckDrawController.v_normalRemainCount))--169942=今日剩余购买次数:
	else
		self.ui.m_normalRemain:setVisible(false)
		self.ui.m_normalLabel:setPositionY(self.ui.m_normalLabel:getPositionY() * 0.75)
	end

	self:setNormalFree()
	if CCCommonUtilsForLua:isFunOpenByKey("get_target_general")==false then
		if HeroLuckDrawController.v_normalFreeCurCount < HeroLuckDrawController.v_normalFreeTotalCount and HeroLuckDrawController.v_normalFreeTime > now then
			if self.m_normalScheduleId then
				self:getScheduler():unscheduleScriptEntry(self.m_normalScheduleId)
			end
			self.m_normalScheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateNormalLeftTime() end, 1, false)
		end
	end
	-- 普通招募卡  212587
	local infoNormal = ToolController:call("getToolInfoForLua", HeroLuckDrawController.ITEMID_NORMAL)
	if infoNormal then
		self.normalOwnCount = infoNormal:call("getCNT")
	end

    self.ui.m_normalOwn:setString(getLang("169937")..tostring(self.normalOwnCount))		--拥有普通招募卡：
	self.ui.m_normal1Cost:setString(tostring(HeroLuckDrawController.v_normal1Cost))
	if CCCommonUtilsForLua:isFunOpenByKey("get_target_general") then
    	self.ui.m_normal10Cost:setString(tostring(HeroLuckDrawController.v_normal10Cost - (HeroLuckDrawController.v_normalFreeTotalCount - HeroLuckDrawController.v_normalFreeCurCount)))
	else
		self.ui.m_normal10Cost:setString(tostring(HeroLuckDrawController.v_normal10Cost))
	end
	self:setActivity(HeroLuckDrawController.TYPE_NORMAL)    

    -- 高级招募
    if HeroLuckDrawController.v_seniorTotalCount > 0 then	-- 当总次数大于0，才显示剩余次数
    	self.ui.m_seniorRemain:setString(getLang("169942")..tostring(HeroLuckDrawController.v_seniorRemainCount))--169942=今日剩余购买次数:
    else
    	self.ui.m_seniorRemain:setVisible(false)
    	self.ui.m_seniorLabel:setPositionY(self.ui.m_seniorLabel:getPositionY() * 0.75)
    end
	self:setSeniorFree()
	if CCCommonUtilsForLua:isFunOpenByKey("get_target_general")==false then
		if HeroLuckDrawController.v_seniorFreeCurCount < HeroLuckDrawController.v_seniorFreeTotalCount and HeroLuckDrawController.v_seniorFreeTime > now then
			if self.m_seniorScheduleId then
				self:getScheduler():unscheduleScriptEntry(self.m_seniorScheduleId)
			end
			self.m_seniorScheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateSeniorLeftTime() end, 1, false)
		end
	end

	-- 高级招募卡  212588
	local infoSenior = ToolController:call("getToolInfoForLua", HeroLuckDrawController.ITEMID_SENIOR)
	if infoSenior then
		self.seniorOwnCount = infoSenior:call("getCNT")
	end
    self.ui.m_seniorOwn:setString(getLang("169938")..tostring(self.seniorOwnCount))		--拥有普通招募卡：
    self.ui.m_senior1Cost:setString(tostring(HeroLuckDrawController.v_senior1Cost))
    self.ui.m_senior10Cost:setString(tostring(HeroLuckDrawController.v_senior10Cost))

	self:setActivity(HeroLuckDrawController.TYPE_SENIOR)  
	
	-- 刷新广告
    local _isNormalCanPlay = LuaAdController:isCanPlay(AD_TYPE.HERO_DRAW_NORMAL)
    local _isSeniorCanPlay = LuaAdController:isCanPlay(AD_TYPE.HERO_DRAW_SENIOR)
	if _isNormalCanPlay and _isSeniorCanPlay then
		if self.m_adSchedule then
			self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
		end
		self:updateAd()
		self.m_adSchedule = self:getScheduler():scheduleScriptFunc(function(dt) self:updateAd() end, 1, false)
	end
end

-- 设置活动显示
function HeroLuckDrawView:setActivity( type )
    if type==HeroLuckDrawController.TYPE_NORMAL then
    	self.ui.m_nHeadNode:getParent():setVisible(false)
    else
    	self.ui.m_sHeadNode:getParent():setVisible(false)
    end
    --新增需求：新增开关，用于控制英雄招募活动前端显示 开关名：general_draw_show
    if not isFunOpenByKey('general_draw_show') then
        return
    end
    -- 用于存储是否更新时间的逻辑
    self.updateTimeList[type] = {time = 0}
	local actData = HeroLuckDrawController:getActivity(type)
    if actData then
    	local heroInfo = HeroManager.getHeroInfoById(actData.item_id)
		if heroInfo then	-- 英雄
			local bg = CCLoadSprite:createSprite(string.format('hero_luckdraw_bg%d.png', tonumber(heroInfo.type or 0)))
            if bg then
                bg:setScale(1.5)
            end
            
            local head = HeroManager.createHeroHead(actData.item_id)
            if head then
                head:setScale(0.7)
                head:setAnchorPoint(cc.p(0.5, 0.5))
            end

            local label = nil
            if actData.activity_type==HeroLuckDrawController.TYPE_ACT_LIMIT then
            	label = getLang('169889')	-- 169889=限时获取
            elseif actData.activity_type==HeroLuckDrawController.TYPE_ACT_RATE then
				label = getLang('169890', actData.para1)	--169890={0}X 概率
			elseif actData.activity_type==HeroLuckDrawController.TYPE_ACT_ENTER then
				label = getLang('169890', actData.para1)..getLang('169889')
            end

            --test
            -- actData.activity_id = "57501"
            -- Dprint('activityId---', actData.activity_id or '')
            if type==HeroLuckDrawController.TYPE_NORMAL then
            	self.ui.m_nHeadNode:getParent():setVisible(true)
            	self.ui.m_nHeadNode:addChild(bg)
            	self.ui.m_nHeadNode:addChild(head)
            	self.ui.m_nHeadLabel:setString(label)
                self.ui.m_btnNormalAct.activity_id = actData.activity_id
            	-- self.ui.m_normalTime:setString(HeroLuckDrawController:getActivityDate(actData))
	            self.updateTimeList[type] = {time = atoi(actData.end_time) / 1000, label = self.ui.m_normalTime}
            else
            	self.ui.m_sHeadNode:getParent():setVisible(true)
            	self.ui.m_sHeadNode:addChild(bg)
            	self.ui.m_sHeadNode:addChild(head)
            	self.ui.m_sHeadLabel:setString(label)
                self.ui.m_btnSeniorAct.activity_id = actData.activity_id
            	-- self.ui.m_seniorTime:setString(HeroLuckDrawController:getActivityDate(actData))
	            self.updateTimeList[type] = {time = atoi(actData.end_time) / 1000, label = self.ui.m_seniorTime}
            end
            self:updateTime()
        end
    end
end

function HeroLuckDrawView:updateTime()
	for _, update in pairs(self.updateTimeList) do
		if update.time > 0 then
	        local offset = tonumber(update.time) - getTimeStamp()
	        if offset <= 0 then
	        	offset = 0
	        end
	        update.label:setString(getLang("164056", format_time(offset)))	--164056=剩余时间：{0}
		end
	end
end

function HeroLuckDrawView:onClickGoActivityNormal( pSender, event )
    -- 跳转到初级招募活动
    local actId = pSender.activity_id
    if actId then
		ActivityController.getInstance():shouActUIById(actId)
		CCSafeNotificationCenter:postNotification("new_activity_week_tab", CCInteger:create(1))
    end
end

function HeroLuckDrawView:onClickGoActivity( pSender, event )
    -- 跳转到高级招募活动
    local actId = pSender.activity_id
    if actId then
		ActivityController.getInstance():shouActUIById(actId)
		CCSafeNotificationCenter:postNotification("new_activity_week_tab", CCInteger:create(2))
    end
end

-- 更新普通招募剩余时间
function HeroLuckDrawView:updateNormalLeftTime(  )
	local now = LuaController:call("getTimeStamp")
	local diffTime = HeroLuckDrawController.v_normalFreeTime - now
	if diffTime > 0 then
		self.ui.m_normalFreeTitle:setString(getLang("169936", CC_SECTOA(diffTime)))
	else
		self:getScheduler():unscheduleScriptEntry(self.m_normalScheduleId)
		self:setNormalFree()
	end	
end

-- 设置普通招募免费标签
function HeroLuckDrawView:setNormalFree(  )
	Dprint("HeroLuckDrawView:setNormalFree")
	if (HeroLuckDrawController.v_normalRemainCount > 0 and HeroLuckDrawController.v_normalFreeCurCount < HeroLuckDrawController.v_normalFreeTotalCount) then
		local now = LuaController:call("getTimeStamp")
		local diffTime = HeroLuckDrawController.v_normalFreeTime - now
		Dprint("HeroLuckDrawView:setNormalFree diffTime=",diffTime)
		if CCCommonUtilsForLua:isFunOpenByKey("get_target_general")==false and diffTime > 0 then
	    	self.ui.m_normalFreeTitle:setVisible(true)
	    	self.ui.m_normalFreeTitle:setString(getLang("169936", CC_SECTOA(diffTime)))
	    	self.ui.m_normal1Icon:setVisible(true)
	    	self.ui.m_normal1Cost:setVisible(true)
	    	self.ui.m_normal1Free:setVisible(false)
	    	return
		else
			self.ui.m_normalFreeTitle:setVisible(true)
			self.ui.m_normalFreeTitle:setString(getLang("169946")..tostring(HeroLuckDrawController.v_normalFreeTotalCount - HeroLuckDrawController.v_normalFreeCurCount).."/"..tostring(HeroLuckDrawController.v_normalFreeTotalCount))
			self.ui.m_normal1Icon:setVisible(false)
	    	self.ui.m_normal1Cost:setVisible(false)
	    	self.ui.m_normal1Free:setVisible(true)
	    	return
	    end
	end

	self.ui.m_normalFreeTitle:setVisible(false)
	self.ui.m_normal1Icon:setVisible(true)
	self.ui.m_normal1Cost:setVisible(true)
	self.ui.m_normal1Free:setVisible(false)
end

-- 更新高级招募剩余时间
function HeroLuckDrawView:updateSeniorLeftTime(  )
	local now = LuaController:call("getTimeStamp")
	local diffTime = HeroLuckDrawController.v_seniorFreeTime - now
	if diffTime > 0 then
		self.ui.m_seniorFreeTitle:setString(getLang("169936", CC_SECTOA(diffTime)))
	else
		self:getScheduler():unscheduleScriptEntry(self.m_seniorScheduleId)
		self:setSeniorFree()
	end	
end

-- 设置高级招募免费标签
function HeroLuckDrawView:setSeniorFree(  )
	Dprint("HeroLuckDrawView:setSeniorFree")
	if (HeroLuckDrawController.v_seniorRemainCount > 0 and HeroLuckDrawController.v_seniorFreeCurCount < HeroLuckDrawController.v_seniorFreeTotalCount) then
		local now = LuaController:call("getTimeStamp")
		local diffTime = HeroLuckDrawController.v_seniorFreeTime - now
		if CCCommonUtilsForLua:isFunOpenByKey("get_target_general") and diffTime > 0 then
			self.ui.m_seniorFreeTitle:setVisible(true)
			self.ui.m_seniorFreeTitle:setString(getLang("169936", CC_SECTOA(diffTime)))
			self.ui.m_senior1Icon:setVisible(true)
			self.ui.m_senior1Cost:setVisible(true)
	    	self.ui.m_senior1Free:setVisible(false)
	    	return
		else
			self.ui.m_seniorFreeTitle:setVisible(true)
			self.ui.m_seniorFreeTitle:setString(getLang("169946")..tostring(HeroLuckDrawController.v_seniorFreeTotalCount - HeroLuckDrawController.v_seniorFreeCurCount).."/"..tostring(HeroLuckDrawController.v_seniorFreeTotalCount))
			self.ui.m_senior1Icon:setVisible(false)
			self.ui.m_senior1Cost:setVisible(false)
	    	self.ui.m_senior1Free:setVisible(true)
	    	return
	    end
	end	

	self.ui.m_seniorFreeTitle:setVisible(false)
	self.ui.m_senior1Icon:setVisible(true)
	self.ui.m_senior1Cost:setVisible(true)
	self.ui.m_senior1Free:setVisible(false)
end

-- 更新广告倒计时
function HeroLuckDrawView:updateAd()
	local _offset = LuaAdController:getNextAdStamp() - getTimeStamp()

	local _adNormal,_adSenior = LuaAdController:getDataByTypes(AD_TYPE.HERO_DRAW_NORMAL,AD_TYPE.HERO_DRAW_SENIOR)
	if _adNormal and _adNormal.open > 0 and _adNormal.cur < _adNormal.max then
		self.ui.m_nodeAdNormal:setVisible(true)
		self.ui.m_btnAdNormal:setEnabled(_offset <= 0)
		if _offset > 0 then
			self.ui.m_labelAdNormal:setString(format_time(_offset))
		else
			self.ui.m_labelAdNormal:setString(string.format('%d/%d', _adNormal.max - _adNormal.cur, _adNormal.max))
		end
	else
		self.ui.m_nodeAdNormal:setVisible(false)
	end

	if _adSenior and _adSenior.open > 0 and _adSenior.cur < _adSenior.max then
		self.ui.m_nodeAdSenior:setVisible(true)
		self.ui.m_btnAdSenior:setEnabled(_offset <= 0)
		if _offset > 0 then
			self.ui.m_labelAdSenior:setString(format_time(_offset))
		else
			self.ui.m_labelAdSenior:setString(string.format('%d/%d', _adSenior.max - _adSenior.cur, _adSenior.max))
		end
	else
		self.ui.m_nodeAdSenior:setVisible(false)
	end
	if self.ui.m_nodeAdNormal:isVisible() == false and self.ui.m_nodeAdSenior:isVisible() == false then
		if self.m_adSchedule then
			self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
		end
	end
end

-- 普通招募：奖池预览
function HeroLuckDrawView:onClickBtnNormalRewardPool(  )
	Dprint("HeroLuckDrawView:onClickBtnNormalRewardPool")
	HeroLuckDrawController:openRewardPool( HeroLuckDrawController.TYPE_NORMAL )
end

function HeroLuckDrawView:onClickBtnNormal1( )
	if self:onClickBtnNormal1Check() then
		self:onClickBtnNormal1Func()
	end
end

-- 普通招募：招募1次
function HeroLuckDrawView:onClickBtnNormal1Func(  )
	
	local scene = ImperialScene:call("getInstance")
	if scene ~= nil then --免费抽卡一次之后主场景再刷新  未免费抽之前 停止刷新 保持状态
		scene:call("setNeedRefreshHeroBuildIco", 0);
	end

	local funinfo = FunBuildController:call("getFunbuildForLua", FUN_BUILD_HALLOFHERO_ID)
	local para = funinfo:getProperty("para")
	local heroCountMax = tonumber(para[1])
	local heroList = HeroManager.getHeroInfo()
	local obtainNum = 0
	for k, v in pairs(heroList) do 
		if v.obtain == true then
			obtainNum = obtainNum + 1 
		end
	end
	local noticeCount = CCUserDefault:sharedUserDefault():getIntegerForKey("HeroLuckDrawNotice", 0)
	noticeCount = noticeCount + 1
	CCUserDefault:sharedUserDefault():setIntegerForKey("HeroLuckDrawNotice", noticeCount)
	local function fun(  )
		-- 如果今日抽卡总次数小于0（不限次），或者剩余次数大于花费就可以抽卡
		if (HeroLuckDrawController.v_normalTotalCount < 0 or HeroLuckDrawController.v_normalRemainCount >= HeroLuckDrawController.v_normal1Cost) then
			-- 如果拥有卡数量大于花费，直接抽卡
			if self.normalOwnCount >= HeroLuckDrawController.v_normal1Cost then
				HeroLuckDrawController:reqLuckDraw(HeroLuckDrawController.ITEMID_NORMAL, 1)
			else
				local now = LuaController:call("getTimeStamp")
				local diffTime = HeroLuckDrawController.v_normalFreeTime - now
				-- 如果当前还有免费次数，并且倒计时为0，直接抽卡
				local funinfo = FunBuildController:call("getFunbuildForLua", FUN_BUILD_HALLOFHERO_ID)
				local para = funinfo:getProperty("para")
				local heroCountMax = para[1]
				if HeroLuckDrawController.v_normalFreeCurCount < HeroLuckDrawController.v_normalFreeTotalCount and (CCCommonUtilsForLua:isFunOpenByKey("get_target_general") or diffTime <= 0) then
					HeroLuckDrawController:reqLuckDraw(HeroLuckDrawController.ITEMID_NORMAL, 1)
				else	
					-- 当前非免费，并且卡不足
					self:buyCard(HeroLuckDrawController.ITEMID_NORMAL)
				end
			end
		else
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("169948"))		--剩余次数不足
		end	
	end
	if obtainNum >= heroCountMax and noticeCount < 4 then 
	    local dia = YesNoDialog:call("show", getLang("169885"), cc.CallFunc:create(fun))-- 169885=您的英雄殿堂已满，继续招募会导致无法招募到完整新英雄（自动转换为碎片），是否继续？
	    dia:call("showCancelButton")
	else
		fun()
	end
end

function HeroLuckDrawView:onClickBtnNormal10( )
	if self:onClickBtnNormal10Check() then
		self:onClickBtnNormal10Func()
	end
end

-- 普通招募：招募10次
function HeroLuckDrawView:onClickBtnNormal10Func(  )
	Dprint("HeroLuckDrawView:onClickBtnNormal10")
	local funinfo = FunBuildController:call("getFunbuildForLua", FUN_BUILD_HALLOFHERO_ID)
	local para = funinfo:getProperty("para")
	local heroCountMax = tonumber(para[1])
	local heroList = HeroManager.getHeroInfo()
	local obtainNum = 0
	for k, v in pairs(heroList) do 
		if v.obtain == true then
			obtainNum = obtainNum + 1 
		end
	end
	local noticeCount = CCUserDefault:sharedUserDefault():getIntegerForKey("HeroLuckDrawNotice", 0)
	noticeCount = noticeCount + 1
	CCUserDefault:sharedUserDefault():setIntegerForKey("HeroLuckDrawNotice", noticeCount)
	local function fun(  )
		-- 如果今日抽卡总次数小于0（不限次），或者剩余次数大于花费就可以抽卡
		if (HeroLuckDrawController.v_normalTotalCount < 0 or HeroLuckDrawController.v_normalRemainCount >= HeroLuckDrawController.v_normal10Cost) then
			if self.normalOwnCount >= HeroLuckDrawController.v_normal10Cost then
				HeroLuckDrawController:reqLuckDraw(HeroLuckDrawController.ITEMID_NORMAL, HeroLuckDrawController.v_normal10Cost)
			else
				local freeCount = HeroLuckDrawController.v_normalFreeTotalCount - HeroLuckDrawController.v_normalFreeCurCount
				if CCCommonUtilsForLua:isFunOpenByKey("get_target_general") and self.normalOwnCount >= HeroLuckDrawController.v_normal10Cost - freeCount then
					HeroLuckDrawController:reqLuckDraw(HeroLuckDrawController.ITEMID_NORMAL, HeroLuckDrawController.v_normal10Cost)
				else
					-- 拥有卡不足
					self:buyCard(HeroLuckDrawController.ITEMID_NORMAL)
				end	
			end			
		else
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("169948"))		--剩余次数不足
		end	
	end
	if obtainNum >= heroCountMax and noticeCount < 4 then 
	    local dia = YesNoDialog:call("show", getLang("169885"), cc.CallFunc:create(fun))-- 169885=您的英雄殿堂已满，继续招募会导致无法招募到完整新英雄（自动转换为碎片），是否继续？
	    dia:call("showCancelButton")
	else
		fun()
	end
end

-- 普通招募：播放视频广告
function HeroLuckDrawView:onClickBtnAdNormal()
	LuaAdController:playVideo(AD_TYPE.HERO_DRAW_NORMAL)
end

-- 高级招募：奖池预览
function HeroLuckDrawView:onClickBtnSeniorRewardPool(  )
	Dprint("HeroLuckDrawView:onClickBtnSeniorRewardPool")
	HeroLuckDrawController:openRewardPool( HeroLuckDrawController.TYPE_SENIOR )
end

function HeroLuckDrawView:onClickBtnSenior1( )
	if self:onClickBtnSenior1Check() then
		self:onClickBtnSenior1Func()
	end
end

-- 高级招募：招募1次
function HeroLuckDrawView:onClickBtnSenior1Func(  )
	Dprint("HeroLuckDrawView:onClickBtnSenior1")
	
	local funinfo = FunBuildController:call("getFunbuildForLua", FUN_BUILD_HALLOFHERO_ID)
	local para = funinfo:getProperty("para")
	local heroCountMax = tonumber(para[1])
	local heroList = HeroManager.getHeroInfo()
	local obtainNum = 0
	for k, v in pairs(heroList) do 
		if v.obtain == true then
			obtainNum = obtainNum + 1 
		end
	end
	local noticeCount = CCUserDefault:sharedUserDefault():getIntegerForKey("HeroLuckDrawNotice", 0)
	noticeCount = noticeCount + 1
	CCUserDefault:sharedUserDefault():setIntegerForKey("HeroLuckDrawNotice", noticeCount)
	local function fun(  )
        	-- 如果今日抽卡总次数小于0（不限次），或者剩余次数大于花费就可以抽卡
		if (HeroLuckDrawController.v_seniorTotalCount < 0 or HeroLuckDrawController.v_seniorRemainCount >= HeroLuckDrawController.v_senior1Cost) then
			-- 如果拥有卡数量大于花费，直接抽卡
			if self.seniorOwnCount >= HeroLuckDrawController.v_senior1Cost then
				HeroLuckDrawController:reqLuckDraw(HeroLuckDrawController.ITEMID_SENIOR, 1)
			else
				local now = LuaController:call("getTimeStamp")
				local diffTime = HeroLuckDrawController.v_seniorFreeTime - now
				-- 如果当前还有免费次数，并且倒计时为0，直接抽卡
				

				if HeroLuckDrawController.v_seniorFreeCurCount < HeroLuckDrawController.v_seniorFreeTotalCount and (CCCommonUtilsForLua:isFunOpenByKey("get_target_general") or diff <= 0) then
					HeroLuckDrawController:reqLuckDraw(HeroLuckDrawController.ITEMID_SENIOR, 1)
				else	
					-- 当前非免费，并且卡不足
					self:buyCard(HeroLuckDrawController.ITEMID_SENIOR)
				end
			end
		else
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("169948"))		--剩余次数不足
		end	
    end
	if obtainNum >= heroCountMax and noticeCount < 4 then 
	    local dia = YesNoDialog:call("show", getLang("169885"), cc.CallFunc:create(fun)) -- 169885=您的英雄殿堂已满，继续招募会导致无法招募到完整新英雄（自动转换为碎片），是否继续？
	    dia:call("showCancelButton")
	else
		fun()
	end
	
end

function HeroLuckDrawView:onClickBtnSenior10( )
	if self:onClickBtnSenior10Check() then
		self:onClickBtnSenior10Func()
	end
end

-- 高级招募：招募10次
function HeroLuckDrawView:onClickBtnSenior10Func(  )
	Dprint("HeroLuckDrawView:onClickBtnSenior10")
	local funinfo = FunBuildController:call("getFunbuildForLua", FUN_BUILD_HALLOFHERO_ID)
	local para = funinfo:getProperty("para")
	local heroCountMax = tonumber(para[1])
	local heroList = HeroManager.getHeroInfo()
	local obtainNum = 0
	for k, v in pairs(heroList) do 
		if v.obtain == true then
			obtainNum = obtainNum + 1 
		end
	end
	local noticeCount = CCUserDefault:sharedUserDefault():getIntegerForKey("HeroLuckDrawNotice", 0)
	noticeCount = noticeCount + 1
	CCUserDefault:sharedUserDefault():setIntegerForKey("HeroLuckDrawNotice", noticeCount)
	local function fun(  )
		-- 如果今日抽卡总次数小于0（不限次），或者剩余次数大于花费就可以抽卡
		if (HeroLuckDrawController.v_seniorTotalCount < 0 or HeroLuckDrawController.v_seniorRemainCount >= HeroLuckDrawController.v_senior10Cost) then
			if self.seniorOwnCount >= HeroLuckDrawController.v_senior10Cost then
				HeroLuckDrawController:reqLuckDraw(HeroLuckDrawController.ITEMID_SENIOR, HeroLuckDrawController.v_senior10Cost)
			else
				-- 拥有卡不足
				self:buyCard(HeroLuckDrawController.ITEMID_SENIOR)
			end			
		else
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("169948"))		--剩余次数不足
		end	
	end
	if obtainNum >= heroCountMax and noticeCount < 4 then 
	    local dia = YesNoDialog:call("show", getLang("169885"), cc.CallFunc:create(fun))-- 169885=您的英雄殿堂已满，继续招募会导致无法招募到完整新英雄（自动转换为碎片），是否继续？
	    dia:call("showCancelButton")
	else
		fun()
	end
end

-- 高级招募：播放视频广告
function HeroLuckDrawView:onClickBtnAdSenior()
	LuaAdController:playVideo(AD_TYPE.HERO_DRAW_SENIOR)
end

function HeroLuckDrawView:onClickInfo2( ... )
	MyPrint("HeroLuckDrawView:onClickInfo2")
	local view = Drequire("game.hero.HeroProbability"):create(2)
	PopupViewController:call("addPopupView", view)
end


function HeroLuckDrawView:onClickInfo1( ... )
	MyPrint("HeroLuckDrawView:onClickInfo1")
	local view = Drequire("game.hero.HeroProbability"):create(1)
	PopupViewController:call("addPopupView", view)
end

-- 购买物品：卡
function HeroLuckDrawView:buyCard( itemid )
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(itemid))
end

-- 帮助
function HeroLuckDrawView:onClickBtnHelp()
	Dprint("HeroLuckDrawView:onClickBtnHelp")
end

-- 打开英雄列表
function HeroLuckDrawView:onClickHeroList(  )
	local lua_path = "game.hero.NewUI_v2.HeroListView"
	local view = Drequire(lua_path):create(1)
	PopupViewController:call("addPopupInView", view)	
end

-- 打开招募之神
function HeroLuckDrawView:onClickHeroPointsRank()
	PopupViewController:call("removePopupView", self)
	local view = Drequire("game.hero.NewUI_v2.HeroRecruitRankView"):create()
	PopupViewController:addPopupInView(view)	
end

function HeroLuckDrawView:onEnter()
	Dprint("HeroLuckDrawView:onEnter")
	-- 显示右侧金币按钮
	UIComponent:call("showPopupView", 4)
	self = tolua.cast(self, "PopupBaseView")
	-- 设置半透明层位置
	self:call("setModelLayerPosition", self.ui.m_baseNode:getPosition())
	
	-- 设置标题
	self:setTitleName(getLang("169945"))	--英雄招募

	local t = tolua.cast(self, "cc.Node")
	local function onRefresh( ref )
		self:refreshView()
	end

	local handler = t:registerHandler(onRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero.luckdraw.refresh")
    registerScriptObserver(self, self.refreshView, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshView, 'LuaAdController:refreshData')
    registerScriptObserver(self, self.refreshView, "LuaAdController:adsFinishPreload")
   	self.m_timeScheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime() end, 1, false) 
end

function HeroLuckDrawView:onExit()
	Dprint("HeroLuckDrawView:onExit")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero.luckdraw.refresh")
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
	unregisterScriptObserver(self, 'LuaAdController:refreshData')
    unregisterScriptObserver(self, "LuaAdController:adsFinishPreload")
	if self.m_normalScheduleId ~= nil then
		self:getScheduler():unscheduleScriptEntry(self.m_normalScheduleId)
	end	
	if self.m_seniorScheduleId ~= nil then
		self:getScheduler():unscheduleScriptEntry(self.m_seniorScheduleId)
	end	
	if self.m_timeScheduleId ~= nil then
		self:getScheduler():unscheduleScriptEntry(self.m_timeScheduleId)
	end	
	if self.m_adSchedule then
		self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
	end
end

-- 获取引导结点
function HeroLuckDrawView:getGuideNode( key )
	Dprint("HeroLuckDrawView:getGuideNode", key)
	if key == 'LUA_luckdraw_n1' then	--普通1次
		self:guideLuckDraw()
		return self.ui.m_normal1Btn
	elseif key == 'LUA_luckdraw_s1' then--高级1次
		self:guideLuckDraw()
		return self.ui.m_senior1Btn
	elseif key == 'AC_back' then
		return UIComponent:call("getInstance"):getProperty("m_popupReturnBtn")
	end
end

function HeroLuckDrawView:guideLuckDraw()
	
end

function HeroLuckDrawView:guideFun()
	-- local dict = CCDictionary:create()
	-- dict:setObject(CCString:create('53500'), 'generalStr')--53500:血吸虫

	-- HeroLuckDrawController:openReward(dict)
	HeroLuckDrawController:openRewardHero("53500", true)
end

--每月 1 号系统时间 0: 00-0: 30 为招募之神榜结算期，在此期间使用招募卡不会计入积分，但当前界面无直观提示，因此每月都有玩家报未计入积分 bug 需后端手动部分
function HeroLuckDrawView:timeNotOpen( )
	local nowtime = getTimeStamp()
	local now = os.date("!*t",nowtime)	--os.date(format,[time])  format为!t返回字符串,为*t返回表，format带!按格林尼治时间进行格式化
	if now.day == 1 and now.hour == 0 and ((now.min > 0) and (now.min < 30)) then
		return true
	end
	return false
end

--在每月 1 号系统时间 0: 00-0: 30 期间，若玩家使用招募卡，则为玩家弹出提示
function HeroLuckDrawView:onClickBtnSenior1Check()
	if self:timeNotOpen() then
		local callback = function() self:onClickBtnSenior1Func() end
		local view = myRequire("game.hero.LuckDraw.HeroLuckDrawYesNoDialog"):create(callback)
		PopupViewController:call("addPopupInView", view)
		return false
	end
	return true
end

function HeroLuckDrawView:onClickBtnSenior10Check()
	if self:timeNotOpen() then
		local callback = function() self:onClickBtnSenior10Func() end
		local view = myRequire("game.hero.LuckDraw.HeroLuckDrawYesNoDialog"):create(callback)
		PopupViewController:call("addPopupInView", view)
		return false
	end
	return true
end

function HeroLuckDrawView:onClickBtnNormal1Check()
	if self:timeNotOpen() then
		local callback = function() self:onClickBtnNormal1Func() end
		local view = myRequire("game.hero.LuckDraw.HeroLuckDrawYesNoDialog"):create(callback)
		PopupViewController:call("addPopupInView", view)
		return false
	end
	return true
end

function HeroLuckDrawView:onClickBtnNormal10Check()
	if self:timeNotOpen() then
		local callback = function() self:onClickBtnNormal10Func() end
		local view = myRequire("game.hero.LuckDraw.HeroLuckDrawYesNoDialog"):create(callback)
		PopupViewController:call("addPopupInView", view)
		return false
	end
	return true
end


return HeroLuckDrawView