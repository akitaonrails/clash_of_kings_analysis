
local BuildQueueLineCell = class("BuildQueueLineCell", cc.Layer)
ccb["BuildQueueLineCellAnim"] = ccb["BuildQueueLineCellAnim"] or {}
local Queue_ST_INIT = -1
local Queue_ST_IDLE = 0
local Queue_ST_WORK = 1
local Queue_ST_LOCK = 2
function BuildQueueLineCell:create(buildType)
	dump("-------call BuildQueueLineCell:create -----")
	local view = BuildQueueLineCell.new()
	Drequire("game.buildQueue.BuildQueueLineCell_ui"):create(view)
	if view:initView(buildType) == false then 
	 	view = nil 
	end

	if CCCommonUtilsForLua:isIosAndroidPad() then
		view:setScale(1.4)
		if BUILD_QUEUE_1ST == buildType then
			view:setPosition(ccp(20, 20))
		else
			view:setPosition(ccp(20, -70))
		end
	else
		if BUILD_QUEUE_1ST == buildType then
			view:setPosition(ccp(0, 0))
		else
			view:setPosition(ccp(0, -75))
		end
	end

	return view
end

function BuildQueueLineCell:initView(qid)
	self.m_qid = qid
	self.animationManager = ccb["BuildQueueLineCellAnim"]["mAnimationManager"]

	registerTouchHandler(self)
	self:setTouchEnabled(true)
    self:setSwallowsTouches(true)
	-- self:setSwallowsTouches(true)
	-- 锤子
	if self.m_qid ~= BUILD_QUEUE_1ST then
		local frame = CCLoadSprite:call("getSF", "hammer2.png")
		self.ui.m_hammerSpr:setSpriteFrame(frame)
	end
	self.m_curState = Queue_ST_INIT
	self.m_saveProgressState = -1
	self.m_saveBtnState = -1

	local clipSize = self.ui.m_build_queue_progressNode:getContentSize()
	self.m_progressClipNode = CCClipNode:call("create", clipSize.width, clipSize.height)
	self.ui.m_build_queue_progressNode:addChild(self.m_progressClipNode)
	self.m_clipSize = clipSize

	self.progressFrameName = "build_queue_progress_green.png"
	self.m_build_queue_progress = CCLoadSprite:call("createSprite", self.progressFrameName)
	self.m_progressClipNode:addChild(self.m_build_queue_progress)
	self.m_build_queue_progress:setAnchorPoint(ccp(0, 0))
	self.m_build_queue_progress:setVisible(false)
	-- self.animationManager:runAnimationsForSequenceNamed()
	self:onEnterFrame()
	return true
end

function BuildQueueLineCell:onEnterFrame()
	local curTime = getWorldTime()
	local queueInfos = GlobalData:call("shared"):getProperty("allQueuesInfo")
	local qInfo = queueInfos[self.m_qid]
	if not qInfo then
		return
	end
	local endTime = qInfo:getProperty("endTime")

	self.ui.m_timeLabel:setScale(1)
	if self.m_curState ~= Queue_ST_LOCK 
		and endTime ~=0 and endTime <= curTime then
		-- 转为未开启队列状态
		self.m_curState = Queue_ST_LOCK
        self:onAddParticle()
		self:runAnimation("Lock")
        self:removeIntroTip()
        self.ui.m_hammerSpr:setVisible(true)
        self:setProgress(0)
        self.ui.m_iconNode:setVisible(false)
    else
    	-- cclog("endTime is: [%d] and curTime is: [%d] m_curState[%d]", endTime, curTime, self.m_curState)
    	if endTime == 0 or endTime > curTime then
    		local lastTime = 0;
            if endTime > 0 then
                lastTime = endTime - curTime 		-- 剩余有效时间
	            -- 空闲或者工作中的状态
	        end

            local m_sumTime = qInfo:getProperty("totalTime")
           	local finishTime = qInfo:getProperty("finishTime")
            self.m_curTime = finishTime - curTime
            if self.m_curState ~= Queue_ST_IDLE and self.m_curTime <= 0 then
            	-- 转为空闲状态
                self:removeIntroTip()
                if self.m_curState == Queue_ST_LOCK then
                    self.ui.m_particleNode:removeAllChildren()
                    -- m_hand3Label->setString(CC_SECTOA(lastTime))
                    self:onShow2Info()		-- 刚租的时候提示
                end
                self.m_curState = Queue_ST_IDLE
                self.m_isFree = false
                self.ui.m_hammerSpr:setVisible(true)
                self:runAnimation("Untitled")
                self:setProgress(0)
		        self.ui.m_iconNode:setVisible(false)
            else
            	-- 工作状态
            	if self.m_curTime > 0 then    
            		--工作中状态
					self:runAnimation("Uping")
                    if self.m_curState ~= Queue_ST_WORK then
                        self.m_curState = Queue_ST_WORK
                        self:setQid(self.m_qid);
                    end
                    self.ui.m_timeLabel:setString(format_time(self.m_curTime))
                    local timeSize = self.ui.m_timeLabel:getContentSize()
                    -- dump(timeSize.width, "timeSize.width is: ")
                    if timeSize.width > 80 then
                    	self.ui.m_timeLabel:setScaleX(80/timeSize.width)
                    end
                    -- self.ui.m_timeLabel:setScaleX(0.5)
                    local freeSpdT = GlobalData:call("shared"):getProperty("freeSpdT")
                    if not self.m_isFree and self.m_curTime <= freeSpdT then
                        self.m_isFree = true
		                self.ui.m_hammerSpr:setVisible(false)
                        self:removeIntroTip()
                    elseif self.m_isFree == false then
                        -- if(self.m_curTime<600){
                        --     addIntroTip();
                        -- }else{
                        --     removeIntroTip();
                        -- }
                    end
	                   -- dump(m_sumTime, "BuildQueueLineCell test m_sumTime 2222 is: ")
                    if m_sumTime > 0 then
	                    local pro = self.m_curTime*100.0/m_sumTime;
	                    self:setProgress(100 - pro)
	                else
	                	self:setProgress(0)
	                end
                else
                	self:runAnimation("Untitled")
                    self:removeIntroTip()
                	self:setProgress(0)
			        self.ui.m_iconNode:setVisible(false)
			        self.ui.m_hammerSpr:setVisible(true)
                    -- 空闲状态
                    if lastTime > 0 then
                        -- if (lastTime == 3600*24 || lastTime == 3600 || lastTime == 600) {
                        --     m_hand3Label->setString(CC_SECTOA(lastTime));
                        --     onShow2Info();
                        -- }
                    end
                end
            end
	    end
    end
end

function BuildQueueLineCell:onEnter()
	dump("BuildQueueLineCell onEnter ~~~~~~~~~~")
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
end

function BuildQueueLineCell:onExit()
	dump("BuildQueueLineCell onExit ~~~~~~~~~~")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function BuildQueueLineCell:onAddParticle()
	self.ui.m_particleNode:removeAllChildren()
	for i = 1, 2 do
		local particle = ParticleController:call("createParticle", "QueueGlow_"..i)
		self.ui.m_particleNode:addChild(particle)
	end
end

function BuildQueueLineCell:removeIntroTip()
	-- TODO
end
function BuildQueueLineCell:onShow2Info()
	-- TODO
end

function BuildQueueLineCell:setProgress(rate)
	-- dump(rate, "BuildQueueLineCell:setProgress rate is: ")
	if rate == 0 then
		self.m_build_queue_progress:setVisible(false)
		if self.m_curState == Queue_ST_LOCK then
			self.ui.m_timeLabel:setString(getLang("101465"))		-- 101465=未开启
			self.ui.m_buildStateLbl:setString(getLang("103059"))  	-- 103059=开启
			self:setBtnColor("green")
			self.m_btnState = 1
		else
			self.ui.m_timeLabel:setString(getLang("164881"))		-- 164881=空闲
			self.ui.m_buildStateLbl:setString(getLang("102126"))  	-- 102126=建造
			self:setBtnColor("yellow")
			self.m_btnState = 2
		end
	else
		-- dump(self.m_isFree, "BuildQueueLineCell:setProgress self.m_isFree is: ")
		if self.m_isFree then
			-- 免费阶段
			self:setSprProgressFrame("build_queue_progress_orange.png")
            self.ui.m_buildStateLbl:setString(getLang("103672"))		-- 103672=免费
			self:setBtnColor("orange")
			self.m_btnState = 3
		else
			self:setSprProgressFrame("build_queue_progress_green.png")
            self.ui.m_buildStateLbl:setString(getLang("104903"))		-- 104903=加速
			self:setBtnColor("green")
			self.m_btnState = 4
		end
		self.m_build_queue_progress:setVisible(true)
		self.m_progressClipNode:setContentSize(CCSize(self.m_clipSize.width * rate / 100, self.m_clipSize.height))
		
	end
end

-- 设置进度条图片
function BuildQueueLineCell:setSprProgressFrame(pngName)
	if self.progressFrameName == pngName then
		return
	end
	self.progressFrameName = pngName
	local frame = CCLoadSprite:call("getSF", pngName)
	if frame then
		self.m_build_queue_progress:setSpriteFrame(frame)
	end
end

function BuildQueueLineCell:setBtnColor(btnType)
	if self.saveBtnType == btnType then
		return
	end

	self.saveBtnType = btnType
	CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_buildStateBtn, "build_queue_btn_"..btnType..".png")
	local frame = CCLoadSprite:call("getSF", pngName)
	if frame then
		self.m_build_queue_progress:setSpriteFrame(frame)
	end
end

function BuildQueueLineCell:getBuildKey(beTrueKey)
    local queueInfos = GlobalData:call("shared"):getProperty("allQueuesInfo")
	local qInfo = queueInfos[self.m_qid]
	local itemId = qInfo:getProperty("key")
	if beTrueKey == true then
		return tonumber(itemId)
	end
	itemId = math.floor(itemId/1000)
	return itemId
end

function BuildQueueLineCell:setQid(qid)
    if qid > 0 and qid ~= QID_MAX then
        self.m_qid = qid
		local itemId = self:getBuildKey()
		local picName = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "pic")
        if(GlobalData:call("shared"):getProperty("contryResType")==0) then
            picName = picName..".png";
        else
            picName = picName.."_"..CC_ITOA(GlobalData:call("shared"):getProperty("contryResType"))..".png";
        end
        local icon = CCLoadSprite:call("createSprite", picName)
        CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 50, true)
        self.ui.m_iconNode:removeAllChildren()
        self.ui.m_iconNode:addChild(icon)
        self.ui.m_iconNode:setVisible(true)
        self.ui.m_hammerSpr:setVisible(false)
    end
end

function BuildQueueLineCell:runAnimation(animName)
	if self.saveAnimName == animName then
		return
	end
	self.saveAnimName = animName
	self.animationManager:runAnimationsForSequenceNamed(animName)
end

function BuildQueueLineCell:checkCanBeTouch()
	local popupViewNum = PopupViewController:call("getInstance"):call("getCurrViewCount")
	if popupViewNum > 0 then
		return false
	end
	if self:isVisible(true) == false then
		return false
	end
	return true;
end

function BuildQueueLineCell:onYesOpen()
	local baseTime = FunBuildController:call("getInstance"):getProperty("building_base_k8")
    QueueController:call("getInstance"):call("rentQueue",BUILD_QUEUE_2ND,baseTime ,true)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local level = playerInfo:getProperty("level")
    local mainCityLv = GlobalDataCtr.getMainCityLevel()
    FBUtiliesInLua:call("appEventHireWorker",mainCityLv,level)
    AppLibHelper:call("triggerEventPromotionForAdwords", eTriggerEventPromotion_HireWorker)
    local param = {cityLevel = mainCityLv, playerLevel = level}
    -- sendAdjustStatistic("RentQueue", param)
end

-- 点击按钮，一般跳转逻辑为：你猜。。。
function BuildQueueLineCell:onStateBtnClick()
	if self:checkCanBeTouch() == true then
		-- self.m_btnState = 1
		if self.m_btnState == 1 then
			-- 开启第二队列
			self:openSecondQueue()
		elseif self.m_btnState == 2 then
			-- 空闲中
			self:onMoveToBuild()
		elseif self.m_btnState == 3 then
			local buildKey = self:getBuildKey(true)
			FunBuildController:call("costCD", buildKey, "", 0, 0)
		elseif self.m_btnState == 4 then
			self:buildSpeedUp()
		end
	end
end

function BuildQueueLineCell:onTouchBegan(x, y)	
	-- dump("BuildQueueLineCell:onTouchBegan(x,y) ~~~~~")
	if isTouchInside(self.ui.m_touchNode, x, y) then
        return self:checkCanBeTouch()
    end
    return false
end

function BuildQueueLineCell:onTouchEnded(x,y)
	-- dump("BuildQueueLineCell:onTouchEnded(x,y) ~~~~~")
	if isTouchInside(self.ui.m_touchNode, x, y) then
		dump(self.m_btnState, "onTouchEnded self.m_btnState is: ")
		if self.m_btnState == 1 then
			-- 开启第二队列
			self:openSecondQueue()
		elseif self.m_btnState == 2 then
			self:onMoveToBuild()
		elseif self.m_btnState == 3 then
			local buildKey = self:getBuildKey(true)
			FunBuildController:call("costCD", buildKey, "", 0, 0)
		elseif self.m_btnState == 4 then
			self:onMoveToUpingBuild()
		end
    end
    return true
end

function BuildQueueLineCell:openSecondQueue()
	local function confirmFunc()
		self:onYesOpen()
	end
    local gold = FunBuildController:call("getInstance"):getProperty("building_base_k9")
    YesNoDialog:call("showButtonAndGold", getLang("102296"), cc.CallFunc:create(confirmFunc), getLang("102174"), gold)
end

function BuildQueueLineCell:onMoveToBuild()
	local function condiction(info)
        local classType = info:getProperty("classType")
        local isBuildType =  classType == 0 or classType == 8
        local gotype = info:getProperty("gotype")
        local isBuildGoType = gotype == 1 or gotype == 2
        local order = info:getProperty("order")
        local state = info:getProperty("state")
        if (isBuildType == false) or  (order <= 0) or (state ~= 0) or (isBuildGoType == false) then
            return false
        else
            return true
        end
    end

    --检查下当前是否已安排建造任务,实现跳转
    local function getArcQuest()
        local currentAchList = QuestController:call("getInstance"):getProperty("currentAchList")
        local min_info
        for k, v in pairs(currentAchList) do
            if condiction(v) then
                if min_info == nil then
                    min_info = v
                elseif min_info:getProperty("order") > v:getProperty("order") then
                    min_info = v
                end
            end
        end
        --如果找到了
        if min_info then
            local itemId = min_info:getProperty("go")
            local gotype = min_info:getProperty("gotype")               
            if gotype == 2 then
                --已有建筑，直接跳转升级
                CCCommonUtilsForLua.jumpToTarget(1, itemId)
            elseif gotype == 1 then
                --去建造
                local scene
                local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
                if layer then
                    scene = ImperialScene:call("getInstance")
                    itemId = scene:call("findCanBuildTile",itemId)
                end                    
                if scene and itemId ~= -1 then
                    --找到空闲坑
                    scene:call("onMoveToBuildAndPlay",itemId)
                else
                    --理应不出现的一种情况
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("102295"))
                end
            else
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("102295"))
            end
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("102295"))
        end
    end
    getArcQuest()
end

function BuildQueueLineCell:onMoveToUpingBuild()
	local itemId = self:getBuildKey()
    CCCommonUtilsForLua.jumpToTarget(1, itemId)
end

function BuildQueueLineCell:buildSpeedUp()
	if self.m_qid ~= QID_MAX then
        if CCCommonUtilsForLua:call("isFunOpenByKey", "speedup_UI") then
        	local itemId = self:getBuildKey()
			require("game.speedup.UseSpeedUpController").getInstance():openUI(ItemSpdMenu.ItemSpdMenu_City, itemId, self.m_qid)
        elseif CCCommonUtilsForLua:call("isFunOpenByKey", "speedup_new") then
        	local view = UseSpeedToolView:call("create", ItemSpdMenu.ItemSpdMenu_City, itemId, self.m_qid)
			PopupViewController:call("addPopupInView", view)
        else
        	PropSpeedupView:call("show", ItemSpdMenu.ItemSpdMenu_City, itemId, self.m_qid)
        end
    end

    
end

return BuildQueueLineCell
