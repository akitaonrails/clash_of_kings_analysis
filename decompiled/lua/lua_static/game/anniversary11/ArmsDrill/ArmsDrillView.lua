local reward_cell_width = 65.25
local reward_count = 9
local boxAnimationType =
{
    Get = 0,
    Open = 1,
    Close = 2
}

local ArmsDrillView = class("ArmsDrillView", cc.Node)
local ccud = cc.UserDefault:getInstance()
function ArmsDrillView:create(id, viewSize) 
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11ArmsDrill_face")
    local view = ArmsDrillView.new()
    Drequire("game.anniversary11.ArmsDrill.ArmsDrillView_ui"):create(view,1,viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function ArmsDrillView:initView(id)
    self.m_id = id
    self.m_boxAni = {}
    self.m_soldier = {}
    self.m_flyRewardData = {}
    self.m_activityEndTime = nil
    self.m_dailyBoxEndTime = nil
    self.m_isOpenBox = false
    self.m_moveCount = 0
    self.reqLeftTime = 0
    self.ctrl = require("game.anniversary11.ArmsDrill.ArmsDrillController").getInstance()

    self.ui.m_helpRedNode:setVisible(false) -- 帮助按钮红点
    self.ui.m_dayRedNode:setVisible(false) -- 每日领奖红点

    tolua.cast(self.ui.m_progressBar, "cc.ProgressTimer")
    self.ui.m_lblAutoName:setString(getLang("52792769"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTen2, getLang("6100034"))

    -- self.m_isOuto = cc.UserDefault:getInstance():getBoolForKey("ArmsDrillView_auto", false)
    self.m_isOuto = false
    -- self.m_soldierIndex = cc.UserDefault:getInstance():getIntegerForKey("ArmsDrillView_soldier_index", -1)
    self.m_soldierIndex = 1 -- 双旦活动只用第一个兵种
    if self.m_soldierIndex == -1 then
        self:setRandomSoldier()
    end
    -- 请求一下援助数据，用于刷新红点
    self.ctrl:reqAllianceSupport()
    self:setBaseUI()
    self:createBoxAnimation()

    if self.ctrl.m_lastState ~= -1 then
        if self.ctrl.m_lastState == "3" then
            self.ui.m_spBg:setSpriteFrame(CCLoadSprite:call("loadResource", "anni11NA_ArmsDrill_bg.png"))
        else
            self.ui.m_spBg:setSpriteFrame(CCLoadSprite:call("loadResource", "anni11NA_ArmsDrill_bg2.png"))
        end
    end

    return true
end

function ArmsDrillView:createBoxAnimation()
    self.ui.m_boxSpine1:setVisible(false)
    self.ui.m_boxSpine2:setVisible(false)
    self.ui.m_boxSpine3:setVisible(false)
    self.ui.m_boxSpine4:setVisible(false)
    
    local particle1 = utils.createSpineAnimation("sk_Anni11NAboxLight.atlas", "skinparticle/sk_Anni11NAboxLight.json")
    if particle1 then 
        particle1:setAnimation(0, "animation", true)
        self.ui.m_boxSpine1:addChild(particle1)
    end
    local particle2 = utils.createSpineAnimation("sk_Anni11NAboxLight.atlas", "skinparticle/sk_Anni11NAboxLight.json")
    if particle2 then 
        particle2:setAnimation(0, "animation", true)
        self.ui.m_boxSpine2:addChild(particle2)
    end
    local particle3 = utils.createSpineAnimation("sk_Anni11NAboxLight.atlas", "skinparticle/sk_Anni11NAboxLight.json")
    if particle3 then 
        particle3:setAnimation(0, "animation", true)
        self.ui.m_boxSpine3:addChild(particle3)
    end
    local particle4 = utils.createSpineAnimation("sk_Anni11NAboxLight.atlas", "skinparticle/sk_Anni11NAboxLight.json")
    if particle4 then 
        particle4:setAnimation(0, "animation", true)
        self.ui.m_boxSpine4:addChild(particle4)
    end
end

function ArmsDrillView:setRandomSoldier()
    -- self.m_soldierIndex = math.random(1,4)
    self.m_soldierIndex = 1
    cc.UserDefault:getInstance():setIntegerForKey("ArmsDrillView_soldier_index", self.m_soldierIndex)
end

function ArmsDrillView:onEnter()
    local function onGetToolChange( ref )
		self:requestCoinCount()
	end
    local handler2 = self:registerHandler(onGetToolChange)
    CCSafeNotificationCenter:registerScriptObserver(self,  handler2, "msg.tool.change")

    registerScriptObserver(self, self.reqActivityInforCallback, "ArmsDrillController_reqActivityInfor_callback")
    registerScriptObserver(self, self.reqAttackCallback, "ArmsDrillController_reqAttack_callback")
    registerScriptObserver(self, self.reqGetBoxRewardCallback, "ArmsDrillController_reqGetBoxReward_callback")
    registerScriptObserver(self, self.reqActivityInforCallback, "ArmsDrillController_reqSupplyReward_callback")
    registerScriptObserver(self, self.refreshMainUi, "ArmsDrillController_reqGetDailyReward_callback")
    registerScriptObserver(self, self.refreshAllianceHelp, "ArmsDrillController_reqAllianceSupport_callback")
    registerScriptObserver(self, self.refreshAllianceHelp, "ArmsDrillController_reqGetAllianceSupport_callback")
    if not self.m_inAttack then
        self.ctrl:reqActivityInfor()
    end

    -- scheduleUpdate(self, self.updateTime)
    self.entry = scheduleLuaScriptFunc(self, self.updateTime)
end

function ArmsDrillView:onExit()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end

    unregisterScriptObserver(self, "ArmsDrillController_reqActivityInfor_callback")
    unregisterScriptObserver(self, "ArmsDrillController_reqAttack_callback")
    unregisterScriptObserver(self, "ArmsDrillController_reqGetBoxReward_callback")
    unregisterScriptObserver(self, "ArmsDrillController_reqSupplyReward_callback")
    unregisterScriptObserver(self, "ArmsDrillController_reqGetDailyReward_callback")
    unregisterScriptObserver(self, "ArmsDrillController_reqAllianceSupport_callback")
    unregisterScriptObserver(self, "ArmsDrillController_reqGetAllianceSupport_callback")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.tool.change")
end

function ArmsDrillView:updateTime()
    if not self.m_activityEndTime then
        if self.m_data then
            if self.m_data.state == "1" or self.m_data.state == "2" then
                local obj = ActivityController:call("getInstance"):call("getActObj", self.ctrl.activityId)
                if obj and obj.showStartTime then
                    self.m_activityEndTime = obj.showStartTime
                end
            elseif self.m_data.endTime then
                self.m_activityEndTime = (tonumber(self.m_data.endTime) or 2199990000000) / 1000
            end
        end
    end

    if not self.m_dailyBoxEndTime then
        if self.m_data and self.m_data.refreshTime then
            self.m_dailyBoxEndTime = (tonumber(self.m_data.refreshTime) or 2199990000000) / 1000
        end
    end

    if self.m_activityEndTime ~= nil then
        local _stamp = GlobalData:call("getTimeStamp")
        local _time = self.m_activityEndTime - _stamp
        if _time >= 0 then
            self.ui.m_labelStamp:setString(getLang("671104")..format_time(_time))
        else
            self.ui.m_labelStamp:setString("00:00:00")
            if self.reqLeftTime == 0  then
                self.reqLeftTime = 3
                self.ctrl:reqActivityInfor()
            end
            self.reqLeftTime = self.reqLeftTime - 1
        end
    end

    if self.m_dailyBoxEndTime ~= nil then
        local _stamp = GlobalData:call("getTimeStamp")
        local _time = self.m_dailyBoxEndTime - _stamp
        if _time >= 0 then
            self.ui.m_lbDailyRewardTime:setString(format_time(_time))
        else
            self.ui.m_lbDailyRewardTime:setString("00:00:00")
        end
    end
end

function ArmsDrillView:reqActivityInforCallback()
    self.m_activityEndTime = nil
    self.m_dailyBoxEndTime = nil
    
    self.m_data = self.ctrl.m_activityData
    self.ctrl:saveRedPoint()

    self:setBaseUI()
    self:playBgAction()
    local winSize = self.ui.m_nodeBg:getContentSize()
    if self.m_data.state == "1" or self.m_data.state == "2" then
        self.ui.m_preContentNode:setVisible(true)
        local preNode = self.ui.m_preContentNode:getChildByTag(1001)
        local function confirmFunc ()
            self.ctrl:reqSupplyReward()
        end
        local function reqDataFunc ()
            self.ctrl:reqActivityInfor()
        end
        local preParams = {
            actId = self.m_id,
            ctrl = self.ctrl,
            rewardTitle = getLang("53119874"),
            rewardContent = getLang("53119875"),
            rewardRule = getLang("53119873",self.m_data.subMaxTimes,self.m_data.subTimeInterval),
            confirmFunc = confirmFunc,
            msgKey = "ArmsDrillController_reqSupplyReward_callback",
            timeoffReqFunc = reqDataFunc
        }
        if not preNode then
            preNode = Drequire("game.anniversary11.Anniversary11PreNode"):create(preParams)
            preNode:setTag(1001)
            self.ui.m_preContentNode:addChild(preNode)
        else
            preNode:refreshNode(preParams)
        end
    elseif self.m_data.state == "3" then
        local preNode = self.ui.m_preContentNode:getChildByTag(1001)
        if preNode then
            preNode:removeFromParent()
        end
        self.ui.m_mainNode:setVisible(true)
        self.ui.m_spBg:setSpriteFrame(CCLoadSprite:call("loadResource", "anni11NA_ArmsDrill_bg.png"))
        -- self.ui.m_spBg:setPositionY(winSize.height + 220) 
        self.ui.m_spBottom:setVisible(true)
        self:refreshMainUi()
    elseif self.m_data.state == "4" then
        local preNode = self.ui.m_preContentNode:getChildByTag(1001)
        if preNode then
            preNode:removeFromParent()
        end
        self.ui.m_contentEnd:setVisible(true)
        local endDesc = CCCommonUtilsForLua:call("getPropById", self.m_id, "endDesc")
        self.ui.m_endDescLabel:setString(getLang(endDesc))
        if tonumber(self.m_data.rank) <= 0 then
            self.ui.m_lbEndRank:setString(getLang("53119818")..getLang("150290"))
        else
            self.ui.m_lbEndRank:setString(getLang("53119818")..atoi(self.m_data.rank))
        end
        self.ui.m_lbEndScore:setString(getLang("53119825")..CC_CMDITOA(atoi(self.m_data.points)))
    end

    self:showAutoBtnAni(self.m_isOuto)

    if not GlobalData:call("getPlayerInfo"):call("isInAlliance") then
        self.ui.m_btnAllianceHelp:setVisible(false)
        self.ui.m_btnDailyBonus:setPositionY(self.ui.m_btnAllianceHelp:getPositionY())
    end

    self:updateTime()
end

function ArmsDrillView:setBaseUI()
    self.ui.m_mainNode:setVisible(false)
    self.ui.m_preContentNode:setVisible(false)
    self.ui.m_contentEnd:setVisible(false)

    local winSize = self.ui.m_nodeBg:getContentSize()
    self.ui.m_spBg:setSpriteFrame(CCLoadSprite:call("loadResource", "anni11NA_ArmsDrill_bg2.png"))
    -- self.ui.m_spBg:setPositionY(winSize.height + 220) 
    self.ui.m_spBottom:setVisible(false)
end

function ArmsDrillView:refreshMainUi(data)
    self:refreshBox(self.m_data.boxInfo)
    self:refreshPoint(self.m_data)
    local score = math.min(tonumber(self.m_data.todayPoints), tonumber(self.m_data.needPoints))
    self.ui.m_lbTodayPoints1:setString(score)
    self.ui.m_lbTodayPoints2:setString("/" .. self.m_data.needPoints)
    local width = self.ui.m_lbTodayPoints1:getContentSize().width + self.ui.m_lbTodayPoints2:getContentSize().width
    self.ui.m_lbTodayPoints1:setPositionX(-width/2)
    self.ui.m_lbTodayPoints2:setPositionX(self.ui.m_lbTodayPoints1:getPositionX() + self.ui.m_lbTodayPoints1:getContentSize().width)
    if score < tonumber(self.m_data.needPoints) then
        self.ui.m_lbTodayPoints1:setColor(cc.c3b(255, 0, 0))
    else
        self.ui.m_lbTodayPoints1:setColor(cc.c3b(207, 174, 114))
    end

    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_spTodyBtn, self.ctrl:isReceiveTodyAward())
    self.ui.m_dailyScoreNode:setVisible(not self.ctrl:isReceiveTodyAward())
    self.ui.m_lbDailyRewardTime:setVisible(self.ctrl:isReceiveTodyAward())
    
    local blood = self.m_data.armyBloodNew
    if not blood then
        blood = self.m_data.armyBlood
    end
    local value = atoi(blood)
    if value ~= 0 and value <= 1 then
        value = value * 100
    end
    local value2 = value/100*100
    local num = tonumber(value2)
    self.ui.m_progressBar:setPercentage(num)
    -- self.ui.m_progressBar:setPercentage(tonumber(self.m_data.armyBlood)/1*100)
    local progress = string.format("%.0f", value/100*100).."%"
    self.ui.m_progressLab:setString(progress)
    self.ui.m_tenCoinTxt:setString("x" .. self.m_data.needItemCount)
    self.ui.m_tenCoinTxt2:setString(getLang("103701"))
    self.ui.keyNumber:setString(self.ctrl:getCostNum())

    -- self:refreshOldKingAni() 冰雪节隐藏老国王
    self:refreshEneyAni(self.m_data)
    self:refreshSoldierAni(self.m_soldierIndex)

    self:initRewardList(self.m_data)

    if self.m_isOuto then
        self:onClickAtk()
    end

    self.ui.m_dayRedNode:setVisible(self.ctrl:getDailyBoxRedPoint())
    self.ui.m_attackBtnRed:setVisible(self.ctrl:checkCostNum())
end

function ArmsDrillView:refreshAllianceHelp()
    self.ui.m_helpRedNode:setVisible(self.ctrl:getAllianceHelpRedPoint())
end

function ArmsDrillView:setTodyBtnGray(isGray)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_spTodyBtn, isGray)
end

function ArmsDrillView:refreshRewardLog(data)
    local array = {}
    if data and data.rewardArr then
        for index, value in ipairs(data.rewardArr) do
            local item = {
                type = value.type,
                value = {
                    id = value.value.itemId,
                    num = value.value.rewardAdd,
                }
            }
            table.insert(array, item)
        end
        for i=1, 3-#array do
            table.insert(array, self.m_rewardList[i])
        end
    else
        for index, value in ipairs(self.m_data.rewardLogs) do
            local item = {
                type = RewardTypeConfig.R_GOODS,
                value = {
                    id = value.itemId,
                    num = value.itemCount,
                }
            }
            table.insert(array, item)
        end
    end
    self.m_rewardList = array
    self.ui:setTableViewDataSource("m_tableView", array)
end

function ArmsDrillView:refreshBox(data)
    for index, value in ipairs(data) do
        self.ui["m_lbBox"..index]:setString(value.count)
        if tonumber(value.count) > 0 then
            self.ui["m_boxSpine"..index]:setVisible(true)
        else
            self.ui["m_boxSpine"..index]:setVisible(false)
        end
    end
end

function ArmsDrillView:refreshPoint(data)
    self.ui.m_lbScore2:setString(getLang("133114")..":")
    self.ui.m_lbRank2:setString(getLang("170008")..":")
    self.ui.m_lbScore:setString(data.points)
    local width = self.ui.m_lbScore:getContentSize().width
    self.ui.m_lbScore:setPositionX(298 - width/2)
    if tonumber(data.rank) <= 0 then
        self.ui.m_lbRank:setString(getLang("150290"))
    else
        self.ui.m_lbRank:setString(data.rank)
    end
    local x = self.ui.m_lbRank2:getPositionX()
    width = self.ui.m_lbRank2:getContentSize().width
    self.ui.m_lbRank:setPositionX(x + width + 5)
    x = self.ui.m_lbScore:getPositionX()
    self.ui.m_lbScore2:setPositionX(x - width/2 - 5)
end

function ArmsDrillView:refreshEneyAni(data)
    local array = self:getAniStr(data, false)
    local str = array[1]
    local ani = array[2]
    if not self[str] then
        self[str] = self:createAnimation("sk_ArmsDrill_enemy_face.atlas", "di_shibing01.json")
        self[str]:setZOrder(10)
        self.ui.m_aniNode:addChild(self[str])
        self[str]:setPosition(cc.p(75, 120)) -- cc.p(68.106, 35.893)
        local function spineEventComplete(event)
            if string.find(event.animation, "_atk") then
                local blood = self.m_data.armyBloodNew
                if not blood then
                    blood = self.m_data.armyBlood
                end
                if blood == "100" or blood == "1" then
                    self.ui.m_progressBar:setPercentage(0)
                    self.ui.m_progressLab:setString("0%")
                else
                    self.m_inAttack = false
                    self:refreshMainUi(self.m_data)
                end
            elseif string.find(event.animation, "_die") then
                self:setRandomSoldier()
                self.m_inAttack = false
                self:refreshMainUi(self.m_data)
            end
        end
        self[str]:registerSpineEventHandler(function(event) spineEventComplete(event) end, spEventType.SP_ANIMATION_COMPLETE)
    end
    self[str]:setVisible(true)
    self[str]:setAnimation(0, ani, true) 
    if data.armyLevel == "1" then
        self.ui.m_progressNode:setPosition(cc.p(75, 280)) -- cc.p(75.332, 153.189)
        self.ui.m_lbEnemy:setString(getLang("53119815"))
    else
        self.ui.m_progressNode:setPosition(cc.p(75, 210)) -- cc.p(75.332, 133.189)
        self.ui.m_lbEnemy:setString(getLang("53119814"))
    end
end

function ArmsDrillView:refreshOldKingAni()
    if not self.m_oldKing then
        self.m_oldKing = self:createAnimation("sk_ArmsDrill_old_king_face.atlas", "king.json")
        self.ui.m_aniNode:addChild(self.m_oldKing)
        self.m_oldKing:setPosition(cc.p(-169.576, 10.701))
    end
    self.m_oldKing:setVisible(true)
end

function ArmsDrillView:refreshSoldierAni(index)
    for i=1,4 do
        if self.m_soldier and self.m_soldier[i] then
            self.m_soldier[i]:setVisible(false)
        end
    end
    if not self.m_soldier[index] then
        self.m_soldier[index] = self:createAnimation("sk_ArmsDrill_soldier"..index.."_face.atlas", "ArmsDrill_soldier"..index..".json")
        self.m_soldier[index]:setZOrder(20)
        self.ui.m_aniNode:addChild(self.m_soldier[index])
        self.m_soldier[index]:setPosition(cc.p(0, -120)) -- cc.p(-74.086, -55.153)
    end
    self.m_soldier[index]:setVisible(true)
    self.m_soldier[index]:setAnimation(0, "idle", true) 
end

function ArmsDrillView:playBgAction()
    if not self.ctrl:getEffectBgAction() then 
        return 
    end 
    if self.firstPlay then
        return
    end
    local key = "ArmsDrillView_playBgAction_"..PlayerInfoController:getUid()
    if self.m_data.state == "1" or self.m_data.state == "2" then
        self.firstPlay = true
        gNotifierCenter:trigger("playBgAction")
        ccud:setBoolForKey(key, false)
        ccud:flush()
    end
end 

function ArmsDrillView:onClickAllianceSupport()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.anniversary11.ArmsDrill.ArmsDrillAllianceSupportView"):create()
    PopupViewController:addPopupView(view)
end

function ArmsDrillView:onBtnRankClick()
    if self.m_data then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        local view = Drequire("game.anniversary11.ArmsDrill.ArmsDrillRankInfoView"):create(self.m_data.state == "4")
        PopupViewController:addPopupInView(view)
    end
end

function ArmsDrillView:onBtnDailyRewardClick()
    if not self.m_data then
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.anniversary11.ArmsDrill.ArmsDrilDailyRewardlView"):create(self)
    PopupViewController:addPopupView(view)
end

function ArmsDrillView:createAnimation(fileName, jsonName)
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local atlas = rootPath .. fileName
    local json = rootPath .. "skinparticle/" .. jsonName
    
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
        if animationObj then         
            return animationObj
        end
    end
    return nil
end

function ArmsDrillView:onClickAddBtn()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ctrl:openGift()
end

function ArmsDrillView:requestCoinCount()
    self.ui.keyNumber:setString(self.ctrl:getCostNum())
end

function ArmsDrillView:onClickAtk()
    if not self.ctrl:checkCostNum() then
        self.m_isOuto = false
        self:showAutoBtnAni(self.m_isOuto)
        LuaController:flyHint("", "", getLang("102198"))
        return
    end
    if self.m_inAttack then
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.m_inAttack = true
    self.ctrl:reqAttack()
end

function ArmsDrillView:setScoreChange(oldData, data)
    local num = data.points - oldData.points
    local boxData1 = data.boxInfo
    local boxData2 = oldData.boxInfo
    local isBox = false
    local boxIndex = -1
    for index, value in ipairs(boxData1) do
        if value.count ~= boxData2[index].count then
            isBox = true
            boxIndex = index
        end
    end
    return {
        num = num,
        isBox = isBox,
        boxIndex = boxIndex,
    }
end

function ArmsDrillView:playAnimation(oldData, data)
    self.m_soldier[self.m_soldierIndex]:setAnimation(0, "atk", false)
    self.m_soldier[self.m_soldierIndex]:addAnimation(0, "idle", true)

    local blood = self.m_data.armyBloodNew
    if not blood then
        blood = self.m_data.armyBlood
    end
    if blood == "1" or blood == "100" then
        -- self.m_oldKing:setAnimation(0, "animation", false) 

        local array = self:getAniStr(oldData, true)
        local str = array[1]
        self[str]:setAnimation(0, array[3], false) 
        self[str]:addAnimation(0, array[4], false) 
    else
        local array = self:getAniStr(oldData, true)
        local str = array[1]
        self[str]:setAnimation(0, array[3], false) 
        self[str]:addAnimation(0, array[2], true) 
        -- self.m_oldKing:setAnimation(0, "animation", false) 
    end
end

function ArmsDrillView:getAniStr(data)
    local str = "m_enemy_" .. data.armyLevel
    local ani = "di"
    if data.armyLevel == "1" then
        ani = "gao"
    end
    return {str, ani.."_idle", ani.."_atk", ani.."_die"}
end

function ArmsDrillView:showAutoBtnAni(isShow)
    if not self.m_autoAni then
        self.m_autoAni = self:createAnimation("sk_ArmsDrill_auto_face.atlas", "ArmsDrill_auto.json")
        self.ui.m_nodeAutoAni:addChild(self.m_autoAni)
    end
	self.m_autoAni:setVisible(isShow)
    if isShow then
        self.m_autoAni:setAnimation(0, "animation", true)
    end
    self.ui.m_sprAuto:setVisible(not isShow)
    cc.UserDefault:getInstance():setBoolForKey("ArmsDrillView_auto", self.m_isOuto)

    self:updateButton(self.m_isOuto)
end

function ArmsDrillView:onBtnAutoClick()
    self.m_isOuto = not self.m_isOuto
    self:showAutoBtnAni(self.m_isOuto)
    if self.m_isOuto then
        self:onClickAtk()
    end
end

function ArmsDrillView:updateButton(isOuto)
    self.ui.m_btnTen2:setVisible(isOuto)
    self.ui.m_nodePlay:setVisible(not isOuto)
    self.ui.m_btnAllNode:setVisible(isOuto)
end

function ArmsDrillView:onClickStopAuto()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.m_isOuto = false
    self:showAutoBtnAni(self.m_isOuto)
end

function ArmsDrillView:onClickRewardLog()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.anniversary11.ArmsDrill.ArmsDrillRewardLogView"):create()
    PopupViewController:addPopupView(view)
end

function ArmsDrillView:onBtnRewardClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.anniversary11.ArmsDrill.ArmsDrillRewardListView"):create()
    PopupViewController:addPopupView(view)
end

function ArmsDrillView:onClickTip()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("53119812")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function ArmsDrillView:onClickBoxReward1()
    self:onClickBox(1)
end

function ArmsDrillView:onClickBoxReward2()
    self:onClickBox(2)
end

function ArmsDrillView:onClickBoxReward3()
    self:onClickBox(3)
end

function ArmsDrillView:onClickBoxReward4()
    self:onClickBox(4)
end

function ArmsDrillView:onClickBox(index)
    if self.m_isOpenBox then
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)

    self.m_openBoxIndex = index
    local result = self.ctrl:reqGetBoxReward(index)
    if not result then
        local view = Drequire("commonView.RewardListShowView"):create({
            btnName = getLang("101274"), 
            titleName = getLang("102139"), 
            extReward = {self.ctrl:getBoxRewardId(index)}
        })
        if not view then 
            return 
        end
        PopupViewController:call("addPopupView", view)
    else
        self.m_isOpenBox = true
    end
end

function ArmsDrillView:reqGetBoxRewardCallback()
    self.m_isOpenBox = false
    self.m_data = self.ctrl.m_activityData
    self:refreshBox(self.m_data.boxInfo)
    local map = {}
    for index, value in ipairs(self.m_data.rewardArr) do
        for i2, v2 in ipairs(value) do
            if map[v2.value.itemId] then
                map[v2.value.itemId].value.rewardAdd = tonumber(map[v2.value.itemId].value.rewardAdd) + tonumber(v2.value.rewardAdd)
                map[v2.value.itemId].value.count = math.max(tonumber(map[v2.value.itemId].value.count), tonumber(v2.value.count))
            else
                map[v2.value.itemId] = v2
            end
        end
    end
    self.m_boxRewardData = {}
    for key, value in pairs(map) do
        value.value.rewardAdd = tostring(value.value.rewardAdd)
        value.value.count = tostring(value.value.count)
        table.insert(self.m_boxRewardData, value)
    end
    self:showBoxAnimation(self.m_openBoxIndex, boxAnimationType.Open)
end

function ArmsDrillView:showOpenBoxView()
    local array = {}
    for index, value in ipairs(self.m_boxRewardData) do
        local item = {
            type = value.type,
            value = {
                id = value.value.itemId,
                num = value.value.rewardAdd,
            }
        }
        table.insert(array, item)
    end
    local view = Drequire('game.anniversary11.ArmsDrill.ArmsDrillBoxRewardView'):create(self.m_boxRewardData, array, self)
    PopupViewController:addPopupView(view)
end

function ArmsDrillView:flyBoxReward(rewardArr, flyItems)
    self:showBoxAnimation(self.m_openBoxIndex, boxAnimationType.Close)

    -- createTableFlyReward(rewardArr)
    local rwdArr = luaToArray(rewardArr)    
	RewardController:call("retReward", rwdArr)

    for index, value in ipairs(flyItems) do
        self:moveRewardList(value)
    end
    self:showRewardLogLineAnimation()
end

function ArmsDrillView:initRewardList(data)
    if self.m_rewardItems then
        return
    end
    local length = #data.rewardLogs
    self.m_rewardItems = {
        index = reward_count,
        array = {}
    }
    local width = self.ui.m_rewardClippingNode:getContentSize().width
    local max = length + 1
    local x = reward_cell_width/2
    for i=1,reward_count do
        local value = data.rewardLogs[reward_count-i]
        local itemData = nil
        if value then
            itemData = {
                type = RewardTypeConfig.R_GOODS,
                value = {
                    id = value.itemId,
                    num = value.itemCount,
                }
            }
        end
        local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
        if itemData then
            item:refreshCell(itemData)
        else
            item:setVisible(false)
        end
        item:setPosition(cc.p(x, 45))
        x = x + reward_cell_width
        item:setAnchorPoint(ccp(0.5, 0.5))
        self.ui.m_rewardParent:addChild(item)
        table.insert(self.m_rewardItems.array, item)
    end

    if length < reward_count - 1 then
        self.m_rewardLineIndex = length
        local x = self.ui.m_rewardPosNode:getPositionX()
        local offset = (reward_count - 2 - length) * reward_cell_width
        self.ui.m_rewardPosNode:setPositionX(x - offset)
        local x2 = self.ui.m_rewardParent:getPositionX()
        self.ui.m_rewardParent:setPositionX(x2 - offset - reward_cell_width)
    end
end

function ArmsDrillView:reqAttackCallback(ref)
    local success = ref:getValue()
    if success then
        self:setFlyRewardData(self.m_data, self.ctrl.m_activityData)
        local oldData = self.m_data
        self.m_data = self.ctrl.m_activityData
        self:showFlyReward()
        self:playAnimation(oldData, self.m_data)
    else
        self.m_inAttack = false
    end
end

function ArmsDrillView:setFlyRewardData(oldData, newData)
    local data = {}
    local temp = newData.rewardArr[1]
    if not newData or not newData.rewardArr[1] or not temp then
        return
    end
    data.itemData = {
        type = temp.type,
        value = {
            id = temp.value.itemId,
            num = temp.value.rewardAdd,
        }
    }

    local num = newData.points - oldData.points
    local boxData1 = newData.boxInfo
    local boxData2 = oldData.boxInfo
    local isBox = false
    local boxIndex = -1
    for index, value in ipairs(boxData1) do
        if value.count ~= boxData2[index].count then
            isBox = true
            boxIndex = index
        end
    end
    data.boxData = {
        num = num,
        isBox = isBox,
        boxIndex = boxIndex,
    }

    local array = self:getAniStr(oldData, false)
    local str = array[1]
    data.startPos = self.ui.m_rewardNode:convertToNodeSpace(ccpAdd(self[str]:convertToWorldSpace(cc.p(0,0)),  ccp(0, 50)))

    table.insert(self.m_flyRewardData, data)
end

function ArmsDrillView:showFlyReward()
    self.ui.m_actionNode:stopAllActions()
    local callFunc = cc.CallFunc:create(function ( ... )
        self:setFlyRewardAni()
    end)
    local sequence = cc.Sequence:create(cc.DelayTime:create(0.5), callFunc)
    self.ui.m_actionNode:runAction(sequence)
end

function ArmsDrillView:setFlyRewardAni()
    local data = table.remove(self.m_flyRewardData, 1)
    if not data then
        return
    end

    local item = Drequire("game.anniversary11.ArmsDrill.ArmsDrillRewardCell"):create()
    item:refreshCell(data.itemData)
    item:setAnchorPoint(cc.p(0.5, 0.5))
    self:flyRewardAni(item, data.itemData, data.startPos)

    if data.boxData.isBox then
        local node = CCLoadSprite:createSprite()
        node:setSpriteFrame(CCLoadSprite:call("loadResource", "anni11NA_ArmsDrill_box"..data.boxData.boxIndex..".png"))
        self:flyRewardAni(node, nil, data.startPos, data.boxData.boxIndex)
    end

    self:runEnergyScaleAction(self.ui.m_lbScore, data.boxData.num)
end

function ArmsDrillView:flyRewardAni(node, itemData, startPos, boxIndex)
    node:setScale(0)
    local x = math.random(-50, 50)
    local y = math.random(-50, 50)
    node:setPosition(ccpAdd(startPos, cc.p(x, y)))
    self.ui.m_rewardNode:addChild(node, 1000)

    local targetPos = nil
    if boxIndex ~= nil then
        targetPos = cc.p(self.ui["m_btnBox"..boxIndex]:getPosition())
    else
        targetPos = cc.p(self.ui.m_rewardPosNode:getPosition())
    end

    local scaleTo = cc.ScaleTo:create(0.5, 1)
    local action = cc.EaseExponentialOut:create(scaleTo)
    local move1 = nil
    if math.random(1, 10) >= 5 and false then
        move1 = cc.MoveBy:create(0.3, cc.p(-1*math.random(50, 150), math.random(100, 100)))
    else
        move1 = cc.MoveBy:create(0.3, cc.p(math.random(50, 100), math.random(100, 150)))
    end
    local move2 = cc.MoveTo:create(0.25, targetPos)
    local callFunc = cc.CallFunc:create(function ( ... )
        -- node:removeFromParent(true)
        if boxIndex == nil then
            self:moveRewardList(itemData)
            self:showRewardLogLineAnimation()
        else
            self:showBoxAnimation(boxIndex, boxAnimationType.Get)
        end
    end)
    local rmv = cc.RemoveSelf:create()
    local sequence = cc.Sequence:create(action, move2, callFunc, rmv)
    node:runAction(sequence)
end

function ArmsDrillView:moveRewardList(data)
    local item = self.m_rewardItems.array[self.m_rewardItems.index]
    item:refreshCell(data)
    item:setVisible(true)
    local x = self.m_moveCount * reward_cell_width
    self.m_moveCount = self.m_moveCount + 1
    local width = self.ui.m_rewardClippingNode:getContentSize().width
    item:setPositionX(x+reward_cell_width/2+width)
    self.m_rewardItems.index = self.m_rewardItems.index + 1
    if self.m_rewardItems.index > #self.m_rewardItems.array then
        self.m_rewardItems.index = 1
    end
    self.m_rewardItems.array[self.m_rewardItems.index]:setVisible(false)
    -- self.ui.m_rewardParent:setPositionX(self.ui.m_rewardParent:getPositionX()-reward_cell_width)

    if self.m_rewardLineIndex ~= nil then
        self.m_rewardLineIndex = self.m_rewardLineIndex + 1
        if self.m_rewardLineIndex < reward_count - 1 then
            self.ui.m_rewardPosNode:setPositionX(self.ui.m_rewardPosNode:getPositionX()+reward_cell_width)
        else
            if self.m_rewardLineIndex >= reward_count then
                self.ui.m_rewardParent:setPositionX(self.ui.m_rewardParent:getPositionX()-reward_cell_width)
            end
        end
    else
        self.ui.m_rewardParent:setPositionX(self.ui.m_rewardParent:getPositionX()-reward_cell_width)
    end
end

function ArmsDrillView:runEnergyScaleAction(node, num)
	local scaleTo = cc.ScaleTo:create(0.2,1.5)
	local scaleTo1 = cc.ScaleTo:create(0.2,0.6)
	local scaleTo2 = cc.ScaleTo:create(0.2, 1)

	local function callback()
		node:stopAllActions()
		node:setScale(1)
	end 

    local func = cc.CallFunc:create(callback)
	local sequence = cc.Sequence:create(scaleTo,scaleTo1,scaleTo2,func)
	node:runAction(sequence)
end

function ArmsDrillView:showRewardLogLineAnimation()
    if not self.m_rewardLogLine then
        self.m_rewardLogLine = self:createAnimation("sk_ArmsDrill_reward_line_face.atlas", "kuanggaoliang.json")
        self.ui.m_rewardLogLineParent:addChild(self.m_rewardLogLine)
    end
    self.m_rewardLogLine:setAnimation(0, "animation", false) 
end

function ArmsDrillView:showBoxAnimation(index, type)
    if not self.m_boxAni[index] then
        self.m_boxAni[index] = self:createAnimation("sk_ArmsDrill_getBox_face.atlas", "baoxiang1234.json")
        self.ui.m_boxAniParent:addChild(self.m_boxAni[index])
        local x, y = self.ui["m_spBox"..index]:getPosition()
        self.m_boxAni[index]:setPosition(x-2.859, y-0.715)

        local function spineEventComplete(event)
            if string.find(event.animation, "_glow") then
                self.m_boxAni[index]:setVisible(false)
                self.ui["m_spBox"..index]:setVisible(true)
            elseif string.find(event.animation, "_open") then
                self:showOpenBoxView()
            else
                self.m_boxAni[index]:setVisible(false)
                self.ui["m_spBox"..index]:setVisible(true)
            end
        end
        self.m_boxAni[index]:registerSpineEventHandler(function(event) spineEventComplete(event) end, spEventType.SP_ANIMATION_COMPLETE)
    end
    self.ui["m_spBox"..index]:setVisible(false)
    self.m_boxAni[index]:setVisible(true)
    local str = nil
    if type == boxAnimationType.Get then
        str = "xiang"..index.."_glow"
    elseif type == boxAnimationType.Open then
        str = "xiang"..index.."_open"
    elseif type == boxAnimationType.Close then
        str = "xiang"..index.."_close"
    end
    self.m_boxAni[index]:setAnimation(0, str, false) 
end

return ArmsDrillView