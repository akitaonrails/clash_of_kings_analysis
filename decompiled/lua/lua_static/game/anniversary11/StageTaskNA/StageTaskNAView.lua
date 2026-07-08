-- 周年庆阶段活动新兵种
local StageTaskNAView = class("StageTaskNAView", cc.Layer)

local ccud = cc.UserDefault:getInstance()
function StageTaskNAView:create(id, viewSize) 
    local view = StageTaskNAView.new()
    Drequire("game.anniversary11.StageTaskNA.StageTaskNAView_ui"):create(view,1,viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function StageTaskNAView:initView(id)
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_bg_face")
    self.ctrl = require("game.anniversary11.StageTaskNA.StageTaskNAController").getInstance()
    self.m_id = id
    local actObj = ActivityController:call("getActObj", tostring(id))
	if not actObj then
		return false
	end
    self.actObj = actObj
    self.v_endTime = GlobalDataCtr.changeTime(atoi(self.ctrl.m_endTime)/1000)
    self.curSel = -1
    self.m_currentStage = -1
    self.clickSprite = nil 
    self.clickSpriteViewTime = 0
    self.isClickSpriteView = false
    self:initSpiderAction()

     local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:registerScriptTouchHandler(onTouch)
    self:setTouchEnabled(true)

    return true
end


function StageTaskNAView:onTouchBegan(x, y)
    -- dump("activityView:onTouchBegan ~~~~~~~~~~")
    return true
end

function StageTaskNAView:onTouchMoved(x, y)
    -- dump("activityView:onTouchMoved ~~~~~~~~~~")
  
end

function StageTaskNAView:onTouchEnded(x, y)
    -- dump("activityView:onTouchEnded ~~~~~~~~~~")
   if ( self.spiderTouchNode and self.spiderTouchNode:isVisible() and isTouchInside(self.spiderTouchNode,x, y))
    or ( self.clickSprite and self.clickSprite:isVisible() and isTouchInside(self.clickSprite,x, y))then
		Dprint("")
        local state = self.ctrl.m_state
        if  state ~= ANNI11_ACT_STATE.RUNNING or state ~= ANNI11_ACT_STATE.SHOW then 
            gNotifierCenter:trigger("playBgAction")
        end 
	end
    
end

function StageTaskNAView:initSpiderAction()
    
    if not self.ctrl:getEffectBgAction() then 
        return 
    end 
    local state = self.ctrl.m_state
    if   state == ANNI11_ACT_STATE.RUNNING then 
        return 
    end 
    -- 冰雪主题 注释掉万圣节蜘蛛动画
    -- if not self.animSpider then
    --     local anim = utils.createSpineAnimation("sk_Anni11NASpider.atlas", "sk_Anni11NASpider.json")
    --     if anim then
    --         self.ui.m_pNodeSpider:addChild(anim)
    --         anim:setAnimation(0, "animation", true)
    --         self.animSpider = anim
   
    --         self.spiderTouchNode = cc.LayerColor:create(cc.c4b(135, 206, 255, 255))
    --         self.spiderTouchNode:setContentSize(cc.size(50, 150))
    --          self.spiderTouchNode:ignoreAnchorPointForPosition(false)
    --      ---   self.spiderTouchNode:setPosition(ccp(25,1000))
    --         --self.spiderTouchNode:setAnchorPoint(cc.p(0.5,0.5))
    --         --self.spiderTouchNode:setVisible(false)
    --         self.ui.m_pNodeSpider:addChild(self.spiderTouchNode)
    --         self.spiderTouchNode:setOpacity(0)
    --         self.animSpider:call("addNodeToBone", "zz",self.spiderTouchNode,3,true)

    --          if state ~= ANNI11_ACT_STATE.RUNNING or state ~= ANNI11_ACT_STATE.SHOW then  
    --             self.clickSprite =  CCLoadSprite:call("createSprite", "anni11NA_click.png")
    --             self.clickSprite:setAnchorPoint(ccp(0.5,0.5))
    --             self.clickSprite:setScale(0.8)
    --            -- self.animSpider:call("addNodeToBone", "kk",self.clickSprite,1,true)
    --             self.ui.m_pNodeSpider:addChild(self.clickSprite)
    --             self:UpdateCickSpriteTime()
    --          end 
    --     end
    -- end
end 
function StageTaskNAView:refreshView(isForce)
    -- state --1预告期 2灰度 3进行中 4结算
    self.m_info = self.ctrl:getInfo()
    self.v_endTime = GlobalDataCtr.changeTime(atoi(self.ctrl.m_endTime)/1000)
    local state = self.ctrl.m_state
    self.ui.m_content:setVisible(state == ANNI11_ACT_STATE.RUNNING)
    local showPre = state <= ANNI11_ACT_STATE.PREVIEW_REWARD
    self.ui.m_preContentNode:setVisible(showPre)
    if not showPre then
        self.ui.m_preContentNode:removeAllChildren()
    end
    self.ui.m_contentEnd:setVisible(state == ANNI11_ACT_STATE.SHOW)
    self.ui.m_bg:setVisible(state ~= ANNI11_ACT_STATE.RUNNING)
    self.ui.m_rankBtn:setVisible(state > ANNI11_ACT_STATE.PREVIEW_REWARD)
    self.ui.m_timeNode:setVisible(state > ANNI11_ACT_STATE.PREVIEW_REWARD)
    local scaleNum = state == ANNI11_ACT_STATE.SHOW and 2.5 or 2.2
    local screenSize = cc.Director:getInstance():getVisibleSize()
    scaleNum = (screenSize.width/640) * scaleNum
    for index = 1, 2 do
        self.ui["m_time_bg"..index]:setScaleX(scaleNum)
    end
    self:updateActityTime()

    if state == ANNI11_ACT_STATE.RUNNING then
        self.stageList = self.ctrl:getStageList()
        if not self.tabNode and #self.stageList > 1 then
            local params = {
                ccbi = "StageTaskTabBtn.ccbi",
                tabList = self.stageList,
                m_tabNode = self.ui.m_tabNode,
                changeTabSelect = function(idx)
                    self:changeTabSelect(idx)
                end
            }
            self.tabNode = Drequire("game.anniversary11.Anniversary11TabNode"):create(params)
            self.ui.m_tabNode:addChild(self.tabNode)
        end
        self.m_currentStage = self.ctrl.m_currentStage~=-1 and self.ctrl.m_currentStage or 1
        self:changeTabSelect(self.m_currentStage, isForce)
        if not isForce and self.tabNode then
            self.tabNode:setOffsetByIdx(self.m_currentStage)
        end
    elseif (state == ANNI11_ACT_STATE.PREVIEW or state == ANNI11_ACT_STATE.PREVIEW_REWARD) then
        local preNode = self.ui.m_preContentNode:getChildByTag(1001)
        local function confirmFunc ()
            self.ctrl.cmd:reqSupplyReward()
        end
        local function reqDataFunc ()
            self.ctrl.cmd:reqData()
        end
        local rewardRuleStr = getLang("53119873",self.m_info.subMaxTimes,self.m_info.subTimeInterval)
        local preParams = {actId=self.m_id,ctrl=self.ctrl,rewardTitle=getLang("53119874"),rewardContent=getLang("53119875"),rewardRule=rewardRuleStr,confirmFunc=confirmFunc,msgKey="MSG_STAGETASKNA_SUPPLYREWARD",timeoffReqFunc=reqDataFunc}
        if not preNode then
            preNode = Drequire("game.anniversary11.Anniversary11PreNode"):create(preParams)
            preNode:setTag(1001)
            self.ui.m_preContentNode:addChild(preNode)
        else
            preNode:refreshNode(preParams)
        end
    elseif state == ANNI11_ACT_STATE.SHOW then -- 结算期
        local endDesc = CCCommonUtilsForLua:call("getPropById", self.m_id, "endDesc")
        self.ui.m_endDescLabel:setString(getLang(endDesc))
        local rank = self.m_info.rank
        local rankStr = atoi(rank) <= 0 and getLang("150290") or rank
        self.ui.m_lbRank:setString(getLang("53119818")..rankStr)
        self.ui.m_lbScore:setString(getLang("53119825")..CC_CMDITOA(atoi(self.m_info.points)))
    end
end

function StageTaskNAView:changeTabSelect(idx, isForce)
    if self.curSel == idx and not isForce then
        return
    end
    if not isForce then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    end
    if idx ~= self.m_currentStage then
        self:openMethodView(idx)
        return
    end
    self.curSel = idx
    local topTableView = self.tabNode and self.tabNode.topTableView or {}
    for i=1,#topTableView do
        topTableView[i]:updateSelect(self.curSel == i)
        local state = self:getStageState(i)
        topTableView[i]:setUnSelectGray(state==4)
    end

    local rewards = self.ctrl:getSortRewardsData()
    local rankStr = atoi(rewards.rank)
    if rewards.rank == "-1" then
        rankStr = getLang("150290")
    end
    self.ui.m_rank:setString(rankStr)
    self.ui.m_sorce:setString(atoi(rewards.points))
    local lbTxtRankSize = self.ui.m_rankTxt:getContentSize()
    self.ui.m_rank:setPositionX(self.ui.m_rankTxt:getPositionX() + lbTxtRankSize.width + 5)
    local lbTxtScoreSize = self.ui.m_sorceDesc:getContentSize()
    self.ui.m_sorce:setPositionX(self.ui.m_sorceDesc:getPositionX() + lbTxtScoreSize.width + 5)
    local name = self.stageList[self.m_currentStage] and getLang(self.stageList[self.m_currentStage].name) or ""
    local str = string.format("%s%s", getLang("53119817",self.m_currentStage), name)
    self.ui.m_stageTxt:setString(str)
    local lbTxtTimeSize = self.ui.m_timeTxt:getContentSize()
    self.ui.m_time:setPositionX(self.ui.m_timeTxt:getPositionX() + lbTxtTimeSize.width + 5)
    --self:addParAni()

    local cellListData = (rewards and rewards.rewardInfo) or {}
	self.ui:setTableViewDataSource("m_contentTable", cellListData)
end


function StageTaskNAView:addParAni()
    if not self.ui.m_aniNode then return end
    if not self.anim then
        local anim = utils.createSpineAnimation("sk_Anni11NAstagelizi.atlas", "skinparticle/sk_Anni11NAstagelizi.json")
        if anim then
            self.ui.m_aniNode:addChild(anim)
            anim:setAnimation(0, "animation", true)
            self.anim = anim
        end
    end
end

function StageTaskNAView:getStageState(idx)
    local stageData = self.stageList[idx]
    local state = -1
    local nowTime = GlobalData:call("getWorldTime")
    local startTime = atoi(stageData.startTime)/1000
    if stageData and (nowTime < startTime) then
        state = 4
    end
    return state
end

function StageTaskNAView:refreshViewForce()
    self:refreshView(true)
end

function StageTaskNAView:updateActityTime()
    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 0.8, false)
    end
end

function StageTaskNAView:UpdateCickSpriteTime() 
    math.randomseed(os.time())
     
    
    self.isClickSpriteView = not self.isClickSpriteView

    local min = self.isClickSpriteView  and 0 or  -1
    local max =  self.isClickSpriteView  and 1 or  0

    self.clickSpriteViewTime = math.random(min,max)
    
    
    local dx =  math.random(-80, 80)
    local dy =  math.random(-50, 50)
    self.clickSprite:setPosition(ccp(dx,dy - 60))
    Dprint( "")
end 
function StageTaskNAView:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        local str = self.ctrl:getGameTimeStr(self.ctrl.m_state, self.v_endTime)
        self.ui.m_labelStamp:setString(str)

        if self.stageList and self.stageList[self.m_currentStage] then
            local endTime = atoi(self.stageList[self.m_currentStage].endTime)/1000
            local _stageLeftTime = endTime - _stamp
            self.ui.m_time:setString(format_time(_stageLeftTime))
            if _stageLeftTime == 0 then
                self.ctrl.cmd:reqData()
            end
        end
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end

    if  self.clickSprite  then 
        local ds  = self.clickSpriteViewTime > 0 and -1  or 1
        self.clickSpriteViewTime = self.clickSpriteViewTime + ds
        if self.clickSpriteViewTime == 0 then 
            self:UpdateCickSpriteTime()
        end 
        self.clickSprite:setVisible(self.clickSpriteViewTime >0)
    end 
end

function StageTaskNAView:onClickTip()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local params = {}
    params.title = getLang("102271")
    params.info = self.ctrl:getActDesc()
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function StageTaskNAView:openMethodView(idx)
    local stageData = self.stageList and self.stageList[idx] or nil
    local view = Drequire("game.anniversary11.StageTaskNA.StageTaskNAMethodView"):create(stageData)
    PopupViewController:addPopupView(view)
end

function StageTaskNAView:onClickMethod()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:openMethodView(self.curSel)
end

function StageTaskNAView:onClickReward()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.anniversary11.StageTaskNA.StageTaskNARewardView"):create()
    PopupViewController:addPopupView(view)
end

function StageTaskNAView:onClickRank()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.anniversary11.StageTaskNA.StageTaskNARankView"):create()
    PopupViewController:addPopupInView(view)
end

function StageTaskNAView:onEnter()
    self.ctrl.cmd:reqData()
    registerScriptObserver(self, self.refreshView, 'MSG_STAGETASKNA_DATA')
    registerScriptObserver(self, self.refreshViewForce, 'MSG_STAGETASKNA_REWARD')
    registerScriptObserver(self, self.refreshViewForce, 'MSG_FESTIVAL_DAILY_TASK_NA')
    registerScriptObserver(self, self.refreshViewForce, 'MSG_STAGETASKNA_SUPPLYREWARD')

    self:refreshView(true)
    self:updateActityTime()
    self.ctrl:saveRedPoint()

    -- 不调用万圣节全屏动画
    -- self:playBgAction()
end
function StageTaskNAView:playBgAction()

    if not self.ctrl:getEffectBgAction() then 
        return 
    end 

    -- local state = self.ctrl.m_state
    -- if   state ~= ANNI11_ACT_STATE.PREVIEW_REWARD then 
    --     return 
    -- end 

   local key = "StageTaskNAView_playBgAction_"..PlayerInfoController:getUid()
   local isPlayer = ccud:getBoolForKey(key, true)
   
   if isPlayer then 
     gNotifierCenter:trigger("playBgAction")
     ccud:setBoolForKey(key, false)
	 ccud:flush()
   end 
end 

function StageTaskNAView:onExit()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    unregisterScriptObserver(self,  "MSG_STAGETASKNA_DATA")
    unregisterScriptObserver(self,  "MSG_STAGETASKNA_REWARD")
    unregisterScriptObserver(self,  "MSG_FESTIVAL_DAILY_TASK_NA")
    unregisterScriptObserver(self,  "MSG_STAGETASKNA_SUPPLYREWARD")
end

return StageTaskNAView