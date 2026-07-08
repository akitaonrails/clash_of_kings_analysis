local DragonCave_New = class("DragonCave_New", function()
        return PopupBaseView:create()
    end
)
DragonCave_New.__index = DragonCave_New

DragonCave_NewViewOwner = DragonCave_NewViewOwner or {}
ccb["DragonCave_NewViewOwner"] = DragonCave_NewViewOwner

local eggClick = false
local actionDuration = 0
local actionCount = 0
local canTouch = true
local Drequire = Drequire

local NewDragonFunc = Drequire("game.NewDragon.NewDragonFunc")
local DragonConfig = require('game.NewDragon.DragonConfig')
------------------------------------------ DragonCave_New Start --------------------------------------------

function DragonCave_New:create(params)
    MyPrint("DragonCave_New:create")
	local view = DragonCave_New.new()
    Drequire("game.NewDragon.DragonCave_New_ui"):create(view, 1)
	if view:initView(params) == false then
		return nil
	end
  	return view
end

function DragonCave_New:initView(params)
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
    self:setIsHDPanel(true)
    registerTouchHandler(self)
    self:call("setTouchEnabled", true)
    self.m_uuid = params.uuid
    self.m_currentOpenLayer = nil

    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        local size = self.ui.m_bottomNode:getContentSize()
        self.ui.m_bottomNode:setContentSize(cc.size(size.width, size.height - Cocos_iPhoneXBottomSpace))
        self.ui.m_bottomNode:setPositionY(Cocos_iPhoneXBottomSpace)
        self.ui.m_shareBtn:setPositionY(self.ui.m_shareBtn:getPositionY() - Cocos_iPhoneXBottomSpace)
    end
    
    self:createIntimacyClipNode()
	self.animationManager = ccb["DragonCave_NewViewOwner"]["mAnimationManager"]
    self:refreshView()

    -- 【awen】龙主界面增加部分属性
    if CCCommonUtilsForLua:isFunOpenByKey('dragon_friend_polish') then
        local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
        if dragonInfo then
            self.ui.m_dragonInfo:setVisible(true)
            local itemId = dragonInfo:call("getItemId")
            --攻击力
            local temp = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "attack"))
            temp = (temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhancePlus)) + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhance)
            self.ui.m_attackValue:setString(tostring(CC_CMDITOA(temp)))

            --暴击几率
            temp = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "crit_rate"))
            temp = temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritRateEnhance)
            self.ui.m_critRate:setString(tostring(CC_CMDITOA(temp)))
            
            --暴击伤害
            temp = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "crit_damage"))
            temp = temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritDamageEnhance)
            self.ui.m_critDamage:setString(tostring(CC_CMDITOA(temp)))
        end
    else
        self.ui.m_dragonInfo:setVisible(true)
    end

    DragonActiveSkillManagerNew.getInstance():reqDataAI(self.m_uuid)
    return true
end

function DragonCave_New:createIntimacyClipNode()
    self.clipNode = CCClipNode:call("create", 240, 204)
    self.clipNode = tolua.cast(self.clipNode, "cc.Node")
    self.clipNode:setAnchorPoint(cc.p(0.5, 0))
    self.clipNode:setContentSize(CCSize(self.clipNode:getContentSize().width, 0))
    self.ui.m_progress:addChild(self.clipNode)

    local spr = CCLoadSprite:call("createSprite", "dragonHeartFull.png")
    spr:setScale(1.5)
    spr:setAnchorPoint(cc.p(0.5, 0))
    spr:setPosition(cc.p(self.clipNode:getContentSize().width / 2, 0))
    self.clipNode:addChild(spr)

    self.intimacyParNode = cc.Node:create()
    local line = CCLoadSprite:call("createSprite", "dragonHeartLine.png")
    line:setAnchorPoint(cc.p(0.5, 1))
    self.intimacyParNode:addChild(line)
    for i=0,1 do
        local par = ParticleController:call("createParticle", "DragonHeartUI_"..tostring(i))
        self.intimacyParNode:addChild(par)
    end
    self.clipNode:addChild(self.intimacyParNode)
    self.intimacyParNode:setPosition(cc.p(self.clipNode:getContentSize().width / 2, 0))
end

function DragonCave_New:refreshView()
    self:initDragonModel()

    if DragonController:call("getIntimacyTipsFlagByUuid", self.m_uuid) then
        self.ui.m_intimacyTipBG:setVisible(true)
        self.animationManager:runAnimationsForSequenceNamed("Default Timeline")
    end

    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    self.ui.m_titleTxt:setString(CCCommonUtilsForLua:call("getNameById", dragonInfo:call("getBaseId")))
    eggClick = false
    canTouch = true
    self.ui.m_intimacyTipBG:setVisible(false)
    if dragonInfo:call("getState") == DragonState.Hatching then
        self.ui.m_speedNode:setVisible(true)
    else
        self.ui.m_speedNode:setVisible(false)
    end

    self.ui.m_powerTxt:setString(getLang("164430", CC_CMDITOA(dragonInfo:call("getPower"))))

    local totalIntimacy = tonumber(CCCommonUtilsForLua:call("getPropById", dragonInfo:call("getItemId"), "friendship"))
    if totalIntimacy > 0 then
        local pro = dragonInfo:call("getIntimacy") / totalIntimacy
        pro = math.min(pro, 1)
        self.clipNode:setContentSize(CCSize(self.clipNode:getContentSize().width, 204 * pro))
        self.intimacyParNode:setPositionY(self.clipNode:getContentSize().height)
        if self.clipNode:getContentSize().height >= 170 or self.clipNode:getContentSize().height < 30 then
            self.intimacyParNode:setVisible(false)
        else
            self.intimacyParNode:setVisible(true)
        end
    else
        self.clipNode:setContentSize(CCSize(self.clipNode:getContentSize().width, 0))
        self.intimacyParNode:setVisible(false)
    end        

    --【awen】龙友好度改百分比
    if CCCommonUtilsForLua:isFunOpenByKey('dragon_friend_polish') then
        if totalIntimacy > 0 then
            self.ui.m_intimacy:setString(string.format('%0.1f%%', tonumber(dragonInfo:call("getIntimacy")) * 100 /totalIntimacy))
        else
            self.ui.m_intimacy:setString('0.0%')
        end
    else
        self.ui.m_intimacy:setString(tostring(dragonInfo:call("getIntimacy")).."/"..tostring(totalIntimacy))
    end
    
    if CCCommonUtilsForLua:call("isFunOpenByKey", "dragon_talentskill") then
        self.ui.m_talentBtnNode:setVisible(true)
    else
        self.ui.m_talentBtnNode:setVisible(false)
    end
    -- 169619=天赋
    self.ui.m_talentTxt:setString(getLang("169619"))

    self.ui.m_upLevelNode:setVisible(false)
    self.ui.m_talentRedPoint:setVisible(false)

    self:updateTalentRedPoint()
    -- 【awen】当前龙是否允许进阶
    if DragonConfig:isUpgradeOpen(dragonInfo:call("getBaseId"), dragonInfo:call("getLevel")) then
        local dragonStage = dragonInfo:call("getGrade")             --当前阶
        local dragonMaxGrade = dragonInfo:call("getMaxGrade")       --当前最大阶
        local dragonExchgGrade = dragonInfo:call("getExchgGrade")   --当前已兑换的阶
        Dprint('DragonCave_New:refreshView grade',dragonStage, dragonMaxGrade, dragonExchgGrade)
        -- 【awen】是否显示升阶按钮：当前龙满足进阶并且还未进阶
        if dragonStage < dragonMaxGrade then
            local _iconFrame =  CCLoadSprite:call("getSF", 'dragon_upgrade_entry.png')
            if _iconFrame then
                self.ui.m_upIcon:setSpriteFrame(_iconFrame)
            end

            for i=1,2 do
                local par = ParticleController:call("createParticle", "QueueGlow_"..tostring(i))
                self.ui.m_upPaticle:addChild(par)
            end

            self.ui.m_upLevelNode:setVisible(dragonStage < dragonMaxGrade)
        end
    end
    
end

function DragonCave_New:updateTalentRedPoint(  )
    self.ui.m_talentRedPoint:setVisible(false)
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end
    local dragonId = dragonInfo:call("getBaseId")
    if DragonConfig:isUpgradeOpen(dragonId, dragonInfo:call("getLevel")) then
        local dragonStage = dragonInfo:call("getGrade")             --当前阶
        local dragonMaxGrade = dragonInfo:call("getMaxGrade")       --当前最大阶
        local dragonExchgGrade = dragonInfo:call("getExchgGrade")   --当前已兑换的阶
        Dprint('DragonCave_New:updateTalentRedPoint grade',dragonStage, dragonMaxGrade, dragonExchgGrade)
        -- 【awen】如果当前有未分配到天赋点，显示红点
        local point = tonumber(DragonActiveSkillManagerNew.getInstance():getTalentPoints(dragonId)) or 0
        Dprint('DragonCave_New:updateTalentRedPoint point',point)
        self.ui.m_talentRedPoint:setVisible(point > 0 or (dragonStage>=dragonMaxGrade) and (dragonExchgGrade < dragonMaxGrade))
    end
end

function DragonCave_New:upgradeGradeCallback(  )
    Dprint('DragonCave_New:upgradeGradeCallback')
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    if DragonConfig:isUpgradeOpen(dragonInfo:call("getBaseId"), dragonInfo:call("getLevel")) then
        local dragonStage = dragonInfo:call("getGrade")             --当前阶
        local dragonMaxGrade = dragonInfo:call("getMaxGrade")       --当前最大阶
        local dragonExchgGrade = dragonInfo:call("getExchgGrade")   --当前已兑换的阶
        Dprint('DragonCave_New:upgradeGradeCallback',dragonStage, dragonMaxGrade, dragonExchgGrade)

        -- 【awen】是否显示天赋红点：当前龙已进阶并且未兑换
        if (dragonStage>=dragonMaxGrade) and (dragonExchgGrade < dragonMaxGrade) then
            Dprint('DragonCave_New:upgradeGradeCallback play anim')
            self.ui.m_upLevelButton:setEnabled(false)
            local nodeParticle = {self.ui.m_nodeParticle1, self.ui.m_nodeParticle2, self.ui.m_nodeParticle3}
            for i=1,3 do
                for j=1,3 do
                    local particle = callItSelfCallFunc(LuaController, "createParticleForLua", string.format('particle/Collection_expF_%d', j))
                    if nil ~=  particle then
                        if (j==1) then
                            particle:setStartColor(cc.c4f(1.0, 0.77, 0, 1.0))
                            particle:setEndColor(cc.c4f(0, 0, 0, 0))
                            particle:setPositionType(1)
                        elseif (j==2) then
                            particle:setStartColor(cc.c4f(1.0, 0.55, 0, 1.0))
                            particle:setEndColor(cc.c4f(1, 0.96, 0.5, 0))
                            particle:setPositionType(0)
                        else                        
                            particle:setStartColor(cc.c4f(1.0, 0.9, 0, 1.0))
                            particle:setEndColor(cc.c4f(0, 0, 0, 0))
                            particle:setPositionType(1)
                        end

                        particle:setAutoRemoveOnFinish(true)
                        nodeParticle[i]:addChild(particle)

                        local srcNodeX = nodeParticle[i]:getPositionX()
                        local srcNodeY = nodeParticle[i]:getPositionY()
                        local desNodeX = self.ui.m_upLevelNode:getPositionX()
                        local desNodeY = self.ui.m_upLevelNode:getPositionY()
                        -- Dprint('DragonCave_New:upgradeGradeCallback srcNodePos',i, srcNodeX,srcNodeY, desNodeX, desNodeY)
                        local move1 = cc.MoveTo:create(2.5, cc.p(desNodeX - srcNodeX, desNodeY - srcNodeY))
                        local ease1 = cc.EaseExponentialOut:create(move1)
                        local scale1 = cc.ScaleTo:create(0.5, 1.5)

                        local function callback() self.ui.m_upLevelNode:setVisible(false) end
                        local call1 = cc.CallFunc:create(callback)

                        local scale2 = cc.ScaleTo:create(0.5, 1)
                        local desNodeX2 = self.ui.m_talentBtnNode:getPositionX() - self.ui.m_moveNode:getPositionX()
                        local desNodeY2 = self.ui.m_talentBtnNode:getPositionY() - self.ui.m_moveNode:getPositionY()
                        local move2 = cc.MoveTo:create(2.5, cc.p(desNodeX2 - srcNodeX, desNodeY2 - srcNodeY))
                        local ease2 = cc.EaseExponentialOut:create(move2)

                        local function callback2() self.ui.m_talentRedPoint:setVisible(true) end
                        local call2 = cc.CallFunc:create(callback2)
                        local rmv = cc.RemoveSelf:create()

                        particle:runAction(cc.Sequence:create(ease1, scale1, call1, scale2, ease2, call2, rmv))
                    end
                end
            end
        end
    end
end

function DragonCave_New:initDragonModel()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    if self.m_dragon3dModel then
        self.m_dragon3dModel:removeFromParent()
    end
    self.m_dragon3dModel = nil
    if self.m_dragonEgg then
        self.m_dragonEgg:removeFromParent()
    end
    self.m_dragonEgg = nil
    self.ui.m_handGuide:setVisible(false)

    if dragonInfo:call("getState") == DragonState.Normal then
        local actionName = "exploreDaiji"
        local pro = dragonInfo:call("getIntimacy") / math.max(1, dragonInfo:call("getIntimacyTopLimit"))
        if pro < 0.3 then
            actionName = "freeDaiji"
        end

        if not IFDDNodeBase:call("IsDownOk", "scroll_bk") then
            actionName = "daiji"
        end

        local baseId = dragonInfo:call("getBaseId")

        -- MyPrint("ewqewqe",baseId)

        local dragon3dModel 
        dragon3dModel = NewDragonFunc.getDragonTexture(baseId, actionName, self.ui.m_dragonNode:getContentSize().width, pro)
        if dragon3dModel then
            self.m_dragon3dModel = dragon3dModel
            self.ui.m_dragonNode:addChild(self.m_dragon3dModel)
            self.m_dragon3dModel:setPosition(cc.p(self.ui.m_dragonNode:getContentSize().width / 2, 0))
            if tonumber(baseId) == 109006 then 
                self.m_dragon3dModel:setPosition(cc.p(self.ui.m_dragonNode:getContentSize().width / 2 + 40, -50))
            end
        end
    elseif dragonInfo:call("getState") == DragonState.Hatching or dragonInfo:call("getState") == DragonState.Hatched then
        local packageName = CCCommonUtilsForLua:call("getPropById", dragonInfo:call("getBaseId"), "package_name")
        local json = DragonController:call("getDragonEggJson", packageName)
        local atlas = DragonController:call("getDragonEggAtlas", packageName)
        self.m_dragonEgg = IFSkeletonAnimation:call("create", json, atlas)
        self.m_dragonEgg:setContentSize(CCSize(2000, 2000))
        self.m_dragonEgg:setToSetupPose()
        self.m_dragonEgg:setAnimation(0, "daiji", true)
        self.m_dragonEgg:setPosition(cc.p(self.ui.m_dragonNode:getContentSize().width / 2, 0))
        self.m_dragonEgg:setScale(2)
        self.ui.m_dragonNode:addChild(self.m_dragonEgg)
        self.ui.m_handGuide:setVisible(true)
        --self.ui.m_handGuide动画
        self.animationManager:runAnimationsForSequenceNamed("Untitled_1")
    end

    if not IFDDNodeBase:call("IsDownOk", "dragonCave") then
        return
    end

    local bgPath = ""
    if dragonInfo:call("getExploreState") == DragonExploreState.Resting or dragonInfo:call("getExploreState") == DragonExploreState.Rewarding then
        -- if self.m_dragon3dModel then
        --     self.m_dragon3dModel:call("UseLight", true)
        -- end
        bgPath = "dCaveBgNew.png"
    elseif dragonInfo:call("getExploreState") == DragonExploreState.Exploring then
        bgPath = "dExploreBgNew.png"
    end

    local sf = CCLoadSprite:call("getSF", bgPath)
    if sf ~= nil then
        self.ui.m_dragonBg:initWithSpriteFrame(sf)
        self.ui.m_dragonBg:setContentSize(sf:getOriginalSize())
    end

    sf = CCLoadSprite:call("getSF", "dragonShadow.png")
    if sf ~= nil then
        local shadow = CCLoadSprite:call("createSprite", "dragonShadow.png")
        shadow:setPosition(cc.p(self.ui.m_dragonNode:getContentSize().width / 2, 0))
        self.ui.m_dragonNode:addChild(shadow, -1)
    end
end

function DragonCave_New:onEnter()
    MyPrint("DragonCave_New:onEnter")
    UIComponent:call("showPopupView", 1)
    UIComponent:call("hideReturnBtn")
    self:refreshView()
    DragonActiveSkillManager.getInstance():startRequestData()
	MyPrint("DragonCave_New:onEnter")
    registerScriptObserver(self, self.refreshView, "msg_dragon_refresh_view")
    registerScriptObserver(self, self.onPopupReturnClick, "msg_dragon_cave_return")
    registerScriptObserver(self, self.upgradeGradeCallback, "DragonCave_New.upgradeGrade")
    registerScriptObserver(self, self.updateTalentRedPoint, "DragonCave_New.talentRedPoint")
    if self.entry == nil then
        local scheduler = cc.Director:getInstance():getScheduler()
        self.entry = scheduler:scheduleScriptFunc(function() self:onEnterFrame() end, 1.0, false)
    end
    self:onEnterFrame()
end

function DragonCave_New:onEnterFrame()
    -- MyPrint("DragonCave_New:onEnterFrame")
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    if dragonInfo:call("getState") == DragonState.Hatching then
        local now = LuaController:call("getTimeStamp")
        local left = dragonInfo:call("getHatchFinishTime") - now
        local total = tonumber(CCCommonUtilsForLua:call("getPropById", dragonInfo:call("getBaseId"), "hatch_time"))
        if left <= 0 then
            DragonController:call("updateDragonInfoByUuid", self.m_uuid)
            return
        end

        if total > 0 then
            local pro = 1 - left / total
            pro = math.max(0, pro)
            pro = math.min(1, pro)
            self.ui.m_progressTxt:setString(format_time(left))
            self.ui.m_speedProgress:setScaleX(pro)
        end
    elseif dragonInfo:call("getState") == DragonState.Normal and canTouch == false then
        actionCount = actionCount + 1
        if actionCount >= actionDuration then
            canTouch = true
        end
    end
end

function DragonCave_New:onExit()
    unregisterScriptObserver(self, "msg_dragon_refresh_view")
    unregisterScriptObserver(self, "msg_dragon_cave_return")
    unregisterScriptObserver(self, 'DragonCave_New.upgradeGrade')
    unregisterScriptObserver(self, 'DragonCave_New.talentRedPoint')
    if self.entry ~= nil then
        local scheduler = cc.Director:getInstance():getScheduler()
        scheduler:unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function DragonCave_New:onClickInformation()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    if dragonInfo:call("getState") ~= DragonState.Normal then
        return
    end

    local nextLevelItemId = CCCommonUtilsForLua:call("getPropById", dragonInfo:call("getItemId"), "nextLevelItemId")
    if nextLevelItemId == "" or nextLevelItemId == "0" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164504"))
        return
    end

    local view = Drequire("game.NewDragon.DragonInfo_New"):create({uuid = self.m_uuid})

    if CCCommonUtilsForLua:isFunOpenByKey("dragon_upgrade_interface_switch") then -- 新龙升级界面
        view = Drequire("game.NewDragon.DragonInfoView"):create({uuid = self.m_uuid})
    end
    self.ui.m_layerNode:addChild(view)
    self.m_currentOpenLayer = view
end

function DragonCave_New:onListShare()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    local name = CCCommonUtilsForLua:call("getNameById", dragonInfo:call("getBaseId"))
    local function shareConfirm()
        local dialog = "164930"
        local msg = getLang(dialog, name)

        if dragonInfo:call("getNickName") ~= "" then
            name = dragonInfo:call("getNickName")
        end
        local dragonSkill = dragonInfo:call("getSkill")
        local skillTbl = string.split(dragonSkill, "|")
        local skillStr = ""
        local skillLevel = ""
        for i=1,#skillTbl do
            local skillInfo = DragonController:call("getDragonSkillInfoByUuid", skillTbl[i])
            if skillInfo ~= nil then
                skillStr = skillStr..skillInfo:call("getItemId")
                skillLevel = skillLevel..tostring(skillInfo:call("getLevel"))
                if i ~= #skillTbl then
                    skillStr = skillStr.."|"
                    skillLevel = skillLevel.."|"
                end
            end
        end

        local param = {
            {
                type = 0,
                text = name,
            },
        }

        local attachmentTbl = {
            description = {
                useDialog = true,
                text = dialog,
                dialogExtra = param
            },
            actionArgs = {
                dragonInfo:call("getBaseId"),
                dragonInfo:call("getItemId"),
                "1",
                CC_CMDITOA(dragonInfo:call("getPower")),
                GlobalData:call("shared"):getProperty("playerInfo"):getProperty("name"),
                name,
                skillStr,
                skillLevel,
            },
        }
        local json = require("CommonLib.dkjson")
        local attachmentId = json.encode(attachmentTbl)

        -- 暂未完成，先注掉
        ChatController:call("getInstance"):call("sendCountryOldChatFromStandalone", channel, 30, msg, dialog, "", attachmentId);
    end

    YesNoDialog:show(getLang("164932", name), shareConfirm)
end

function DragonCave_New:onPopupReturnClick()
    dump("DragonCave_New:onPopupReturnClick 1111111")
    if self.m_currentOpenLayer ~= nil then
        self.m_currentOpenLayer:removeFromParent()
        self.m_currentOpenLayer = nil
        return
    end

    dump("DragonCave_New:onPopupReturnClick 1111111")
    PopupViewController:call("goBackPopupView")
end

function DragonCave_New:OnClickSkill()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    if dragonInfo:call("getState") ~= DragonState.Normal then
        return
    end
    if CCCommonUtilsForLua:call("isFunOpenByKey", "dragon_skill_one_key_swallowed") then 
        local view = myRequire("game.NewDragon.NewDragonSkillView"):create({uuid = self.m_uuid})
        self.ui.m_layerNode:addChild(view)
        self.m_currentOpenLayer = view
    else
        local view = myRequire("game.NewDragon.DragonSkill_New"):create({uuid = self.m_uuid})
        self.ui.m_layerNode:addChild(view)
        self.m_currentOpenLayer = view
    end
end

function DragonCave_New:OnClicktalent(  )
    MyPrint("DragonCave_New:OnClicktalent")
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    if dragonInfo:call("getState") ~= DragonState.Normal then
        return
    end

    -- 【awen】是否使用新天赋
    local isUseNew = false
    if CCCommonUtilsForLua:call("isFunOpenByKey", "new_dragon_talentskill") then
        local dragonId = dragonInfo:call("getBaseId")
        if DragonConfig:isUpgradeOpen(dragonId, dragonInfo:call("getLevel")) then
            local dragonStage = dragonInfo:call("getGrade")             --当前阶
            local dragonMaxGrade = dragonInfo:call("getMaxGrade")       --当前最大阶

            isUseNew = dragonStage>=dragonMaxGrade
        end
    end

    if isUseNew then
        local DragonTalentView = Drequire("game.NewDragon.DragonTalentView")
        local view = DragonTalentView:create(self.m_uuid, self)
        PopupViewController:call("addPopupInView", view)
    else
        local DragonActiveSkillView = myRequire("game.NewDragon.DragonActiveSkillView")
        local view = DragonActiveSkillView.create(self.m_uuid, self)
        --dump(view, "view is: ")
        --PopupViewController:call("addPopupInView", view)
        local winsize = cc.Director:getInstance():getIFWinSize()
        local dh = winsize.height - 852
        if CCCommonUtilsForLua:call("isIosAndroidPad") then
            dh = winsize.height - 2048
            dh = dh / 2.4
        end
        MyPrint("dh >> ", dh)
        if view then
            view:setPositionY(dh)
            self.ui.m_layerNode:addChild(view)
            self.m_currentOpenLayer = view
        end
    end
    
end

function DragonCave_New:onClickIntimacy()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    if dragonInfo:call("getState") ~= DragonState.Normal then
        return
    end
    local viewSize = self:getContentSize()
    local view = myRequire("game.NewDragon.DragonFriendly_New"):create({uuid = self.m_uuid}, viewSize)
    self.ui.m_layerNode:addChild(view)
    self.m_currentOpenLayer = view
end

function DragonCave_New:OnClickSpeed()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    PropSpeedupView:call("show", 1, 0, 0, 3, DragonController:call("getDragonIndexByUuid", self.m_uuid), dragonInfo:call("getHatchFinishTime"))
end

function DragonCave_New:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_dragonNode, x, y) then
        return true
    end
    return false
end

function DragonCave_New:onTouchMoved(x, y)
end

function DragonCave_New:onTouchEnded(x, y)
    if isTouchInside(self.ui.m_dragonNode, x, y) then
        if self.m_dragonEgg and not eggClick then
            self:showBornAnimation()
            return
        end

        if self.m_dragon3dModel and canTouch then
            self:showClickAnimation()
            return
        end
    end
end

function DragonCave_New:showClickAnimation()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    local actionName = "exploreTouch"
    -- if dragonInfo:call("getExploreState") == DragonExploreState.Resting then
        -- actionName = "freeTouch"
    -- end
    local pro = dragonInfo:call("getIntimacy") / math.max(1, dragonInfo:call("getIntimacyTopLimit"))
    if pro < 0.3 then
        actionName = "freeTouch"
    end

    if not IFDDNodeBase:call("IsDownOk", "scroll_bk") then
        return
    end
    if self.m_dragon3dModel.resource_type == 1 then
        return
    end

    self.m_dragon3dModel:call("setAction", actionName, false)
    actionDuration = self.m_dragon3dModel:call("getActionDurationTime")
    actionCount = 0
    canTouch = false
    SoundController:call("playEffects", "ui_dragon_v5")
end

function DragonCave_New:showBornAnimation()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    if dragonInfo:call("getState") ~= DragonState.Hatched then
        return
    end
    eggClick = true
    self.ui.m_handGuide:setVisible(false)
    self.m_dragonEgg:setAnimation(0, "zhakai", false)
    self.m_dragonEgg:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
end

function DragonCave_New:addBornParticle()
    if self.m_dragonEgg == nil then
        return
    end

    for i=0,3 do
        local particle = ParticleController:call("createParticle", "Eggbreake_"..tostring(i))
        particle:setPosition(cc.p(0, 60))
        particle:setAutoRemoveOnFinish(true)
        self.ui.m_dragonNode:addChild(particle)
    end

    local particle1 = ParticleController:call("createParticle", "DragonEgg_0")
    particle1:setPosition(cc.p(135 + self.ui.m_dragonNode:getContentSize().width / 2, 60))
    particle1:setAutoRemoveOnFinish(true)
    self.ui.m_dragonNode:addChild(particle1)

    local particle2 = ParticleController:call("createParticle", "DragonEgg_0")
    particle2:setPosition(cc.p(-90 + self.ui.m_dragonNode:getContentSize().width / 2, 60))
    particle2:setAutoRemoveOnFinish(true)
    self.ui.m_dragonNode:addChild(particle2)
end

function DragonCave_New:bornAnimationEnd()
    if self.m_dragonEgg then
        self.m_dragonEgg:setVisible(false)
    end
    DragonController:call("dragonHatchingFinish", self.m_uuid)
end

function DragonCave_New:spineEventHandler(event)
    MyPrint("DragonCave_New:spineEventHandler animation is "..event.animation)
    if event.animation == "zhakai" then
        self.m_dragonEgg:setAnimation(0, "liekai", false)
        self:addBornParticle()
    elseif event.animation == "liekai" then
        self:bornAnimationEnd()
    end

    --lua里注册spine的事件需要调用registerSpineEventHandler,参数event会有一些动画相关的参数，如animation,track,loopCount,evnet
    --通过event的参数去进行相关的操作
    --切记unregisterSpineEventHandler完全无用，不要使用，如果最终想清除注册的事件需要把spinet移除
end


-- 【awen】点击进阶按钮
function DragonCave_New:onUpLevelButtonClick(  )
    local view = Drequire("game.NewDragon.DragonAdvancedStageView").create(self.m_uuid)
    PopupViewController:call("addPopupView", view)
end 

return DragonCave_New

