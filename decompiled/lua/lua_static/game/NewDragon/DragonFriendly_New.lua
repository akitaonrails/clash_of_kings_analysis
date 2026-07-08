local DragonFriendly_New = class("DragonFriendly_New", function()
        return cc.Layer:create()
    end
)
DragonFriendly_New.__index = DragonFriendly_New

DragonFriendly_NewViewOwner = DragonFriendly_NewViewOwner or {}
ccb["DragonFriendly_NewViewOwner"] = DragonFriendly_NewViewOwner

local Drequire = Drequire
local tiegemenSkillId = "622900"
local SkillController = Drequire("game.skill.SkillController")

-------------------------------------- 消息逻辑部分 ended --------------------------------------
local UseSkillCommand = class("UseSkillCommand", LuaCommandBase)
local USE_SKILL_COMMAND = "skill.use"
function UseSkillCommand.create(skillId, uuid, dragonId)
    local ret = UseSkillCommand.new()
    ret:initWithName(USE_SKILL_COMMAND)
    ret:putParam("skillId", CCString:create(tostring(skillId)))
    ret.m_skillId = skillId
    ret.m_dragonId = dragonId
    ret:putParam("dragonUuid",CCString:create(tostring(dragonId)))
    ret:putParam("gUid", CCString:create(tostring(uuid)))
    return ret
end

function UseSkillCommand:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= USE_SKILL_COMMAND then
        return false
    end
    
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    if params:objectForKey("errorCode") ~= nil then
        local errorCode = params:valueForKey("errorCode"):getCString()
        LuaController:flyHint("", "", getLang(errorCode))
        return true
    end

    GeneralManager:call("getInstance"):call("updateSKillCdTime", self.m_skillId, dict)

    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_dragonId)
    local maxIntimacy = dragonInfo:call("getIntimacyTopLimit")

    dragonInfo:call("setIntimacy", maxIntimacy)
    CCSafeNotificationCenter:call("postNotification", "msg_dragon_refresh_view")
    return true
end
-------------------------------------- 消息逻辑部分 ended --------------------------------------

------------------------------------------ DragonFriendly_New Start --------------------------------------------

function DragonFriendly_New:create(params, viewSize)
	local view = DragonFriendly_New.new()
    Drequire("game.NewDragon.DragonFriendly_New_ui"):create(view, 0, viewSize)
	if view:initView(params) == false then
		return nil
	end
  	return view
end

function DragonFriendly_New:initView(params)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self.m_uuid = params.uuid

    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        self.ui.m_intimacyNode:setPositionY(self.ui.m_intimacyNode:getPositionY() + Cocos_iPhoneXBottomSpace)
    end
    
	self.animationManager = ccb["DragonFriendly_NewViewOwner"]["mAnimationManager"]
    self:bindNode()
    self:createIntimacyClipNode()
    self:refreshView()

    local activeInfo = DragonController:call("getActiveDragonInfo")
    if activeInfo == nil then
        return
    end
    local activieUuid = activeInfo:call("getUuid")
    if self.m_uuid == activieUuid then
        self.ui.m_skillBaseNode:setVisible(true)
    else
        self.ui.m_skillBaseNode:setVisible(false)
    end
    self.ui.m_skillBaseNode:setVisible(true)
    --【awen】龙友好度改百分比
    if CCCommonUtilsForLua:isFunOpenByKey('dragon_friend_polish') then
        if CCCommonUtilsForLua:isFunOpenByKey("dragon_new_ui_switch") then
            self.ui.m_LabelBG:setVisible(true)
        else
            self.ui.m_LabelBG:setVisible(false)
        end
        -- 139342  龙的友好度百分比越高，其在战斗中发挥的实际战斗效果也将越强！当友好度为0%时，将无法参与出征
        self.ui.m_desc:setString(getLang('139342'))
    else
        self.ui.m_desc:setString('')
    end
    return true
end

function DragonFriendly_New:bindNode()
    self.m_spr = {}
    self.m_spr[0] = self.ui.m_greetSprite
    self.m_spr[1] = self.ui.m_chatSprite
    self.m_spr[2] = self.ui.m_handshakeSprite
    self.m_spr[3] = self.ui.m_fondleSprite
    self.m_label = {}
    self.m_label[0] = self.ui.m_greetLabel
    self.m_label[1] = self.ui.m_chatLabel
    self.m_label[2] = self.ui.m_handshakeLabel
    self.m_label[3] = self.ui.m_fondleLabel
end

function DragonFriendly_New:createIntimacyClipNode()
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

function DragonFriendly_New:refreshView()
    self.ui.m_intimacyTipBG:setVisible(false)
    self.ui.m_skillBtn:setEnabled(true)
    if DragonController:call("getIntimacyTipsFlagByUuid", self.m_uuid) then
        self.ui.m_intimacyTipBG:setVisible(true)
        self.animationManager:runAnimationsForSequenceNamed("Default Timeline")
    end

    self.ui.m_exploreTipBG:setVisible(false)
    if DragonController:call("getExploreRewardTipsFlag", DragonController:call("getDragonIndexByUuid", self.m_uuid)) then
        self.ui.m_exploreTipBG:setVisible(true)
        self.animationManager:runAnimationsForSequenceNamed("Default Timeline")
    end

    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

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
        self.ui.m_intimacy:setString(string.format('%0.1f', tonumber(dragonInfo:call("getIntimacy")) * 100 /totalIntimacy)..'%')
    else
        self.ui.m_intimacy:setString(tostring(dragonInfo:call("getIntimacy")).."/"..tostring(totalIntimacy))
    end

    self:refreshGift()

    self:refreshSkillInfo()
end

function DragonFriendly_New:refreshGift()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end
    
    self.canSend = {}
    local gift = CCCommonUtilsForLua:call("getPropById", dragonInfo:call("getBaseId"), "gift")
    local giftTbl = string.split(gift, "|")
    local totalIntimacy = tonumber(CCCommonUtilsForLua:call("getPropById", dragonInfo:call("getItemId"), "friendship"))
    for i=1,#giftTbl do
        local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(giftTbl[i]))
        if toolInfo ~= nil and toolInfo:call("getCNT") > 0 then
            local canAddIntimacy = 0
            if toolInfo:getProperty("para1") ~= "" then
                canAddIntimacy = tonumber(toolInfo:getProperty("para1"))
            elseif toolInfo:getProperty("para2") ~= "" then
                canAddIntimacy = tonumber(toolInfo:getProperty("para2")) * totalIntimacy / 100
            end

            self.canSend[#self.canSend + 1] = { itemId = giftTbl[i], add = canAddIntimacy}
        end
    end
    local function sort(a,b)
        return a.add < b.add 
    end
    table.sort( self.canSend, sort )

    -- 旧有逻辑
    -- local itemId = "210374"
    -- local dialog = getLang("165094")
    -- if #self.canSend > 0 then
    --     itemId = self.canSend[1].itemId
    --     dialog = CCCommonUtilsForLua:call("getNameById", itemId)
    --  end
    -- local pic = CCCommonUtilsForLua:call("getIcon", itemId)
    -- local spr = CCLoadSprite:call("createSprite", pic)
    -- CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 50, true)
    -- self.ui.m_giftNode:addChild(spr)
    -- self.ui.m_giftLabel:setString(dialog)

    -- 新增逻辑
    local dialog = getLang("165094")
    if #self.canSend > 0 then
        dialog = getLang("164328")
    end
    self.ui.m_giftLabel:setString(dialog)

    -- 新增功能暂时不开
    -- self.ui.m_giftSpr:setVisible(false)
    -- self.ui.m_skillBaseNode:setVisible(false)
end

function DragonFriendly_New:showCommTips(commType)
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end


    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)

    local commLimit = CCCommonUtilsForLua:call("getPropById", dragonInfo:call("getBaseId"), "communicate_cond")
    local commLimitTbl = string.split(commLimit, "|")
    local now = LuaController:call("getTimeStamp")
    local friendly = dragonInfo:call("getIntimacy")
    local totalFriendly = tonumber(CCCommonUtilsForLua:call("getPropById", dragonInfo:call("getItemId"), "friendship"))
    local commAdd = string.split(CCCommonUtilsForLua:call("getPropById", dragonInfo:call("getItemId"), "communicate_friendship"), "|")
    local pro = 0
    if totalFriendly > 0 then
        pro = friendly / totalFriendly * 100
    end

    if pro < tonumber(commLimitTbl[commType + 1]) then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164327", tostring(pro).."%"))
        return false
    end

    if dragonInfo:call("getIntimacyCDEndTime", commType) > now then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164352"))
        return false
    end

    if friendly >= totalFriendly then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164420"))
        return false
    end

    if friendly + tonumber(commAdd[commType + 1]) + CCCommonUtilsForLua:call("getEffectValueByNum", 480 + commType)  > totalFriendly then
        local function addIntimacy()
            DragonController:call("addIntimacyByType", self.m_uuid, commType)
            self:playCommAnimation(commType)
        end
        YesNoDialog:show(getLang("164419"), addIntimacy)
    else
        DragonController:call("addIntimacyByType", self.m_uuid, commType)
        self:playCommAnimation(commType)
    end
end

function DragonFriendly_New:playCommAnimation(commType)
    local startPt = self.m_spr[commType]:convertToWorldSpace(ccp(self.m_spr[commType]:getPosition()))
    local spr = CCLoadSprite:call("createSprite", "dragonHeartFull.png")
    spr:setScale(0.3)
    local pt = self:convertToNodeSpace(startPt)
    spr:setPosition(pt)
    self:addChild(spr)
    local endPt = self.ui.m_progress:getParent():convertToWorldSpace(ccp(self.ui.m_progress:getPosition()))
    endPt = self:convertToNodeSpace(endPt)

    local fadeoutAction = cc.FadeIn:create(0.125)
    local delay = cc.DelayTime:create(0.375)
    local seq = cc.Sequence:create(delay, fadeoutAction)
    local function callback() self:addIntimacyPar() end
    local func = cc.CallFunc:create(callback)
    spr:runAction(cc.Sequence:create(cc.Spawn:create(cc.MoveTo:create(0.5, endPt),seq),cc.RemoveSelf:create(),func))
end

function DragonFriendly_New:addIntimacyPar()
    local endPt = self.ui.m_progress:getParent():convertToWorldSpace(ccp(self.ui.m_progress:getPosition()))
    endPt = self:convertToNodeSpace(endPt)
    for i=0,5 do
        local par = ParticleController:call("createParticle", "DragonHeartHit_"..tostring(i))
        par:setPosition(endPt)
        par:setAutoRemoveOnFinish(true)
        self:addChild(par)
    end
end

function DragonFriendly_New:onClickGreet()
    self:showCommTips(0)
end

function DragonFriendly_New:onClickChat()
    self:showCommTips(1)
end

function DragonFriendly_New:onClickExplore()
    local view = Drequire("game.NewDragon.DragonExploreView"):create(DragonController:call("getDragonIndexByUuid", self.m_uuid))
    PopupViewController:call("addPopupView", view)
end

function DragonFriendly_New:onClickGift()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    if #self.canSend == 0 then
        local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
        local view = ItemGetMethodView:create("210374")
        PopupViewController:call("addPopupView", view)
        return
    end

    local view = myRequire("game.NewDragon.DragonSendGiftView_New"):create(DragonController:call("getDragonIndexByUuid", self.m_uuid))
    PopupViewController:call("addPopupView", view)
end

function DragonFriendly_New:sendGift()
    if #self.canSend == 0 then
        return
    end
    local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.canSend[1].itemId))
    if toolInfo == nil then
        return
    end
    DragonController:call("addIntimacyByUsingTool", self.m_uuid, toolInfo:getProperty("uuid"), 1)
end

function DragonFriendly_New:onClickFondle()
    self:showCommTips(3)
end

function DragonFriendly_New:onClickHandshake()
    self:showCommTips(2)
end

function DragonFriendly_New:onEnter()
    self:refreshView()
    registerScriptObserver(self, self.refreshView, MSG_DRAGON_REFRESH_VIEW)
    if self.entry == nil then
        local scheduler = cc.Director:getInstance():getScheduler()
        self.entry = scheduler:scheduleScriptFunc(function() self:onEnterFrame() end, 1.0, false)
    end
    self:onEnterFrame()
end
function DragonFriendly_New:onEnterFrame()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    local now = LuaController:call("getTimeStamp")
    local commAdd = string.split(CCCommonUtilsForLua:call("getPropById", dragonInfo:call("getItemId"), "communicate_friendship"), "|")
    local totalIntimacy = tonumber(CCCommonUtilsForLua:call("getPropById", dragonInfo:call("getItemId"), "friendship"))
    for i=0,3 do
        local flag = dragonInfo:call("getIntimacyTypeAvailable", i) and dragonInfo:call("getIntimacyCDEndTime", i) < now
        CCCommonUtilsForLua:call("setSpriteGray",self.m_spr[i], not flag)
        local str = ""
        if dragonInfo:call("getIntimacyCDEndTime", i) < now then
            if commAdd[i + 1] ~= nil then
                local total = atoi(commAdd[i + 1]) + CCCommonUtilsForLua:call("getEffectValueByNum", 481 + i)
                --【awen】龙友好度改百分比
                if CCCommonUtilsForLua:isFunOpenByKey('dragon_friend_polish') then
                    if totalIntimacy > 0 then
                        str = string.format('+%0.1f%%', math.min(100, total * 100 / totalIntimacy))
                    else
                        str = string.format("+%s", total)
                    end
                else
                    str = string.format("+%s", total)
                end
            end
        else
            local left = dragonInfo:call("getIntimacyCDEndTime", i) - now
            str = format_time(left)
        end
        self.m_label[i]:setString(str)
    end
    if self.skillBtnState == 1 then
        self:refreshSkillInfo()
    end
end

function DragonFriendly_New:onExit()
    unregisterScriptObserver(self, "msg_dragon_refresh_view")
    if self.entry ~= nil then
        local scheduler = cc.Director:getInstance():getScheduler()
        scheduler:unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function DragonFriendly_New:onTouchBegan(x, y)
    if not touchInside(self.ui.m_skillBtn, x, y) then
        return true
    end
end

function DragonFriendly_New:onTouchMoved(x, y)
end

function DragonFriendly_New:onTouchEnded(x, y)
    if touchInside(self.ui.m_touchNode, x, y) then
        CCSafeNotificationCenter:call("postNotification", "msg_dragon_cave_return")
    elseif not touchInside(self.ui.m_functionLayer, x, y) then
        CCSafeNotificationCenter:call("postNotification", "msg_dragon_cave_return")
    end
end

---------------------------------- 龙技能铁哥们逻辑 Start ----------------------------------
function DragonFriendly_New:refreshSkillInfo()
    --兼容判断
    local function checkHaveUnLock()
        local isUnLock = false --判断该技能是否已解锁
        local curSkillList = SkillController.getInstance():getCurSkillList()
        -- 该技能在三个天赋系内均存在，故而选择第一个
        local tiegemenSkill = curSkillList["50000"][tiegemenSkillId]
        local generalInfo = GlobalData:call("getSelfGeneralInfo") 
           
        if nil ~= generalInfo then                     
            if nil~=tiegemenSkill and tiegemenSkill:getProperty("level")>0 then
                return true
            end
            local superMap = generalInfo:getProperty("generalSkillMaps")
            for i, map in pairs(superMap) do
                local isUnLock1 = generalInfo:call("checkHaveStudy", tiegemenSkillId, i)
                if isUnLock1 == true then
                    return true
                end
            end   
        end
        return isUnLock
    end
    
    if checkHaveUnLock() == false then
        -- 未学习
        self.skillBtnState = 0
        CCCommonUtilsForLua:setSpriteGray(self.ui.m_skillPic, true)
        -- self.ui.m_skillLbl:setString(getLang("164624"))
        self.ui.m_skillLbl:setString("")
    else
        -- 判断是否在冷却中
        local cdTime = GeneralManager:call("getInstance"):call("getSkillCdEndTime", tiegemenSkillId)
        local curTime = getWorldTime()
        if cdTime > 0 then
            -- 还在冷却中
            self.skillBtnState = 1
            CCCommonUtilsForLua:setSpriteGray(self.ui.m_skillPic, true)
            self.ui.m_skillLbl:setString(format_time(cdTime))
        else
            -- 可以使用
            self.skillBtnState = 2
            CCCommonUtilsForLua:setSpriteGray(self.ui.m_skillPic, false)
            self.ui.m_skillLbl:setString(getLang("164624"))
        end
    end
end

function DragonFriendly_New:onClickSkillBtn()
    if self.skillBtnState == 0 then
        --FlyHint:call("createNoWait", "", "", getLang("118005"))
        local function confirmFunc()
            PopupViewController:call("removeAllPopupView")
            local dict = CCDictionary:create() 
            dict:setObject(CCString:create("ScienceListView"), "name")
            LuaController:call("openPopViewInLua", dict)
        end
        local tips = getLang("118005")
        local view = YesNoDialog:show(tips, confirmFunc)
        view:call("setYesButtonTitle",getLang("118006"))
        YesNoDialog:showCancelButton(view)
    elseif self.skillBtnState == 1 then
        -- 冷却中不管
    elseif self.skillBtnState == 2 then
        -- 这个显示啥？
        local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
        if dragonInfo:call("getInMarch") then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("164642"))
            return
        elseif dragonInfo:call("getIntimacy") >= dragonInfo:call("getIntimacyTopLimit") then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("164643"))
            return
        else
            local function confirmFunc()
                local uuid = SkillController.getInstance():getGeneralInfo():getProperty("uuid")
                local cmd = UseSkillCommand.create(tiegemenSkillId, uuid, self.m_uuid)
                cmd:send()
                self.ui.m_skillBtn:setEnabled(false)
            end
            local cdTime = tonumber(CCCommonUtilsForLua:getPropById(tiegemenSkillId, "cd_time")) or 0
            local SKILL_CD = 415
            local effectNum = tonumber(CCCommonUtilsForLua:call("getEffectValueByNum",SKILL_CD)) or 80
            local gapTime = cdTime*60*(1-effectNum/100)
            local tips = getLang("164640", getLang(dragonInfo:call("getName")), getLang(dragonInfo:call("getNickName")), dragonInfo:call("getIntimacy")) .. "\n"..getLang("105459", format_time(gapTime))
            --【awen】龙友好度改百分比
            if CCCommonUtilsForLua:isFunOpenByKey('dragon_friend_polish') then
                local totalIntimacy = tonumber(CCCommonUtilsForLua:call("getPropById", dragonInfo:call("getItemId"), "friendship"))
                if totalIntimacy > 0 then
                    local process = string.format('%0.1f%%', tonumber(dragonInfo:call("getIntimacy")) * 100 /totalIntimacy)
                    tips = getLang("164640", getLang(dragonInfo:call("getName")), getLang(dragonInfo:call("getNickName")), process) .. "\n"..getLang("105459", format_time(gapTime))
                else
                    tips = getLang("164640", getLang(dragonInfo:call("getName")), getLang(dragonInfo:call("getNickName")), '0.0%') .. "\n"..getLang("105459", format_time(gapTime))
                end
            end
            local view = YesNoDialog:show(tips, confirmFunc)
            YesNoDialog:showCancelButton(view)
        end
    end
end
---------------------------------- 龙技能铁哥们逻辑 Ended ----------------------------------

return DragonFriendly_New