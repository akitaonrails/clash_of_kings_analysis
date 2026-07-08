--[[ 
    龙技能单元格 
]]
local DragonSkillTblCell = class("DragonSkillTblCell", function() return cc.TableViewCell:create() end)
DragonSkillTblCell.__index = DragonSkillTblCell
local DragonSkillUtils = Drequire('game.NewDragon.DragonSkillUtils')
-- 第八个槽位
local SPECIAL_INDEX = 7
local FOREVER_INDEX = 9--第10个技能槽永久槽位
-- 新龙技能槽位作用号 6307
local EFFECT_VALUE_DRAGON_SKILL = 6307
local ACTIVE_ITEM_ID = 36007563
local ACTIVE_ITEM_ID_2 = 36011681
local FOREVER_UNLOCK_ITEM = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_skill", "k2")) or  36012319
local MAX_STAR = 6

------------------------------------------ DragonSkillTblCell Start --------------------------------------------
function DragonSkillTblCell:create(idx)
    local view = DragonSkillTblCell.new()
    Drequire("game.NewDragon.NewDragon_V2.DragonSkillTblCell_ui"):create(view,0)
    view:initView()
    return view
end

function DragonSkillTblCell:updateSpecialCell()
    self.ui.m_btnInfo:setVisible(true and (not self:isNostalgicDragon()))
    self.ui.m_iconBase:removeAllChildren()
    local leftTime = self.m_dragonInfo and (self.m_dragonInfo:call("getSkill8EndTime") - getTimeStamp()) or 0
    if leftTime > 0 then
        self.ui.m_activeNode:setVisible(false)
        self.ui.m_btnNode:setPositionY(0)
        self.m_skill8EndTime = self.m_dragonInfo:call("getSkill8EndTime")
        self:tryInitScheduler()
    else
        self.ui.m_activeNode:setVisible(true)
        self.ui.m_btnNode:setPositionY(-15)
        self:removeScheduler()
        local itemData = {type = 0, itemId = ACTIVE_ITEM_ID}
        LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconBase, 25, nil, nil, nil, true)
        local nCount = self:getActiveItemNum()
        local txtColor = nCount >= 1 and cc.c3b(222,222,222) or cc.c3b(255,35,35)
        self.ui.m_activeItemNum:setColor(txtColor)
        self.ui.m_activeItemNum:setString(string.join('', '(', nCount, '/1)'))
    end
end
function DragonSkillTblCell:updateForeverCell()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.dragonUuid)
    if dragonInfo == nil then
        return
    end
    CCCommonUtilsForLua:call("setButtonTitle",self.ui.m_btn3,getLang("169869"))
    self.ui.m_btnInfo:setVisible(false)
    local skillUnlockLevel = DragonController:call("getDragonSkillUnlockLevel", self.dragonUuid, self.m_skillIndex)
    local dragonLevel = dragonInfo:call("getLevel")
    local a = dragonInfo:call("getSkill9EndTime")
    local isForeverUnlock = dragonInfo:call("getSkill9EndTime") == 0
    self.ui.m_foreverNode:setVisible(not isForeverUnlock and dragonLevel >= skillUnlockLevel)
    if  isForeverUnlock then
        return
    end
    self.ui.m_unlock:setVisible(true)
    CCCommonUtilsForLua:call("setSpriteGray", self.spr, true)
    CCCommonUtilsForLua:call("setSpriteGray", self.sprBg, true)
    self.ui.m_btnChange:setVisible(false)
    self.ui.m_btn1:setVisible(false)
    self.ui.m_btn2:setVisible(false)
    self.ui.m_btn3:setVisible(true)
   
    local itemData = {type = 0, itemId = FOREVER_UNLOCK_ITEM}
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconForever, 25, nil, nil, nil, true)
    local nCount = getToolCount(FOREVER_UNLOCK_ITEM)
    local txtColor = nCount >= 1 and cc.c3b(222,222,222) or cc.c3b(255,35,35)
    self.ui.m_lbForeverCost:setColor(txtColor)
    self.ui.m_lbForeverCost:setString(string.join('', '(', nCount, '/1)'))

end
function DragonSkillTblCell:onClickActiveBtn()
    local toolInfo = ToolController:call("getToolInfoForLua", ACTIVE_ITEM_ID)
    local toolNum, canUseItemId = self:getActiveItemNum()
    if toolNum < 1 then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(ACTIVE_ITEM_ID)
        if view then
            PopupViewController:addPopupView(view)
        else
            YesNoDialog:call("show", getLang("E100165"))
        end
        return
    end

    local confirm = function()
        ToolController:call("useTool", canUseItemId, 1, true, nil, "", self.dragonUuid)
    end
    YesNoDialog:call("showYesNoFun", getLang("104955", toolInfo:call("getName")), cc.CallFunc:create(confirm), getLang("confirm"), nil, getLang("cancel_btn_label"))
end

function DragonSkillTblCell:getActiveItemNum()
    local info = ToolController:call("getToolInfoByIdForLua", ACTIVE_ITEM_ID)
    local nCount = info and info:call("getCNT") or 0
    local info2 = ToolController:call("getToolInfoByIdForLua", ACTIVE_ITEM_ID_2)
    local nCount2 = info2 and info2:call("getCNT") or 0
    return nCount + nCount2, nCount2 > 0 and ACTIVE_ITEM_ID_2 or ACTIVE_ITEM_ID
end

function DragonSkillTblCell:onClickBtnInfo()
    local params = {}
    params.title = getLang("165832") -- 165832=详情
    -- 6100059=1.该龙技能栏位，可以正常装备、更换和卸下龙技能，是否用道具激活不影响以上功能的使用
    -- 6100060=2.如果未激活槽位，则该槽位装备的龙技能属性不生效，激活后该栏位龙技能属性生效
    params.info = string.format("%s\n%s", getLang("6100059"), getLang("6100060"))
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function DragonSkillTblCell:onEnterFrame()
    self.ui.m_btnNode:setPositionY(0)
    if self.m_skillIndex == SPECIAL_INDEX then
        local leftTime = self.m_skill8EndTime and (self.m_skill8EndTime - getTimeStamp()) or 0
        if leftTime > 0 then
            self.ui.m_activeNode:setVisible(false)
            self.ui.m_timeLabel:setVisible(true)
            self.ui.m_timeLabel:setString(getLang("6100063", format_time(leftTime)))
        else
            self.ui.m_activeNode:setVisible(true)
            self.ui.m_btnNode:setPositionY(-15)
            self.ui.m_timeLabel:setVisible(false)
            self:removeScheduler()
        end
    else
        self.ui.m_activeNode:setVisible(false)
        self.ui.m_timeLabel:setVisible(false)
        self:removeScheduler()
    end
   
    if isFunOpenByKey("onNostalgicDragon") then 
        self.ui.m_timeLabel:setVisible(false)
    end 
    
end

function DragonSkillTblCell:tryInitScheduler()
    if not self.entry then
        self:onEnterFrame()
        self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:onEnterFrame() end, 1, false)
    end
end

function DragonSkillTblCell:removeScheduler()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function DragonSkillTblCell:initView()
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
    self.ui.m_skillStrengthNode:setVisible(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1, getLang("164824"))   --164824=升级
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn2, getLang("5000030"))  --5000030=强化
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn3, getLang("169869"))   --169869=解锁
    self.ui.m_btn1:setVisible(false)
    self.ui.m_btn2:setVisible(false)
    self.ui.m_btn3:setVisible(false)
end

function DragonSkillTblCell:refreshCell(info, idx)
    self.ui.m_btn1:setVisible(false)
    self.ui.m_btn2:setVisible(false)
    self.ui.m_btn3:setVisible(false)
    self.ui.m_modelTip:setString("")
    self.ui.m_btnNode:setPositionY(0)
    self.info = info
    self.idx = idx
    self.uuid = self.info.uuid
    self.rootView = self.info.rootView
    self.dragonUuid = self.info.dragonUuid
    self.fromModel = self.info.fromModel
    self.modelData = self.info.modelData

    if idx == 0 then 
        LuaScriptGuideController:getInstance():addUI("DragonSkill_INF_1", self.ui.m_btn2)
        LuaScriptGuideController:getInstance():addUI("DragonSkill_INF_2", self.ui.m_activeBtn)
        LuaScriptGuideController:getInstance():addUI("DragonSkill_INF_3", self.ui.m_btn1)
    end

    -- if self.m_entryId then
    --     cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
    --     self.m_entryId = nil 
    -- end
    -- self.m_entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:callLater(dt) end, 0.3+ idx * 0.05, false)
    local dragonInfo = DragonController:call("getDragonInfoByUuid",self.dragonUuid)
    self.m_dragonInfo = dragonInfo
    if dragonInfo == nil then
        return
    end
    -- self.ui.m_skillNameNode:removeAllChildren()
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.info.uuid)
    
    if self.fromModel and self.modelData and self.modelData.fake then
        self.ui.m_modelTip:setString(getLang("52034825"))
    elseif skillInfo == nil then
        return
    end

    -- 新增龙技能槽位特殊处理
    self.m_skillIndex = skillInfo and skillInfo:call("getIndex") or 0
    self.ui.m_s9Bg:setVisible( self.m_skillIndex~=FOREVER_INDEX)
    self.ui.m_s9BgForever:setVisible(self.m_skillIndex==FOREVER_INDEX)
    if self.fromModel then self.m_skillIndex = self.info.index end
    if self.m_skillIndex == SPECIAL_INDEX then
        self:updateSpecialCell()

        if   GlobalDataCtr.checkIsGreenServer() then 
            self.ui.m_btnInfo:setVisible(false)
        end 
    else
        self.ui.m_btnInfo:setVisible(false)
        self.ui.m_activeNode:setVisible(false)
        self.ui.m_timeLabel:setVisible(false)
        self:removeScheduler()
    end

    if self.fromModel and skillInfo then
        local ownerId = skillInfo:call("getOwnerId")
        local dragonId = dragonInfo:call("getBaseId")
        if ownerId ~= "" and ownerId ~= dragonId then
            local oDragonName = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", ownerId, "name")
            self.ui.m_modelTip:setString(getLang("52034823", getLang(oDragonName)))
        end
    end

    local tag = 1234

    local skillId = ""
    local skillLevel = 1
    local strenLevel = 0

    if skillInfo then
        skillId = skillInfo:call("getItemId")
        skillLevel = skillInfo:call("getLevel")
        strenLevel = skillInfo:call("getStrenLevel")
    else
        skillId = self.modelData.skillId
        skillLevel = self.modelData.level
        strenLevel = self.modelData.strengthenLevel
    end

    local descDialog = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "desc")
    local descNum = DragonController:getDragonSkillDescValue(skillId, skillLevel, true, true)
    local maxLevel = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "maxlv"))
    local nextNum = DragonController:getDragonSkillDescValue(skillId, skillLevel + 1)
    local maxNum = DragonController:getDragonSkillDescValue(skillId, maxLevel)
    local dragonSkillSuitId = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "dragon_skill_suit_id")
    local dragonSkillSuitIcon = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "dragon_skill_suit_icon")
    if dragonSkillSuitId ~= nil and dragonSkillSuitId ~= "" then
        self.ui.m_nodeSuit:setVisible(true)
        self.ui.m_sprSuit:setSpriteFrame(CCLoadSprite:call("loadResource", dragonSkillSuitIcon .. ".png"))
    else
        self.ui.m_nodeSuit:setVisible(false)
    end

    local skillDesc = DragonController:getDragonSkillDesc(getLang(descDialog), tostring(descNum), skillId)
    self.ui.m_skillDesc:setString(skillDesc)
    
    --战斗力
    local power = DragonController:getDragonSkillPower(skillId, strenLevel, skillLevel)
    self.ui.m_lblPower:setString(CC_CMDITOA(power))
    self.ui.m_nodePower:setVisible(power > 0)

    local btn1Str = skillLevel >= maxLevel and "MAX" or getLang("164824") 
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1, btn1Str)
    self.ui.m_btn1:setEnabled(skillLevel < maxLevel)
    if skillLevel <= maxLevel and self.ui.m_activeNode:isVisible() then
        self.ui.m_btn1:setPositionY(65)
        self.ui.m_btn2:setPositionY(65)
    else
        self.ui.m_btn1:setPositionY(90)
        self.ui.m_btn2:setPositionY(90)
    end

    --  强化相关
    self.ui.m_label_base:removeChildByTag(tag)
    
    local can_strength = ""
    local strength_desc = ""
    local boost_level = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "boost_level") --最高强化等级
    local advanced_level = tonumber(luaXmlController:getPropByIdGroup("dragon_skill", skillId, "advanced_level"))
    --达到最大等级后再显示强化按钮
    self.ui.m_sprNode:removeAllChildren()
    self.ui.m_strengthLabel:setString("")
    self.ui.m_strenStarBG:setVisible(false)     
    if boost_level ~= "" and skillLevel >= maxLevel then 
        local maxStrenLv = tonumber(boost_level)
       
        local btn1Str = strenLevel >= maxStrenLv and "MAX" or getLang("5000030") 
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn2, btn1Str)
        self.ui.m_btn2:setEnabled(strenLevel < maxStrenLv)
        local maxStarNodeNum = DragonSkillUtils.getAdvancedLevelUIStar(advanced_level) or tonumber(boost_level)
       
        for i = 1, MAX_STAR do
            local starBg = self.ui['m_starBg'..i]
            starBg:setVisible(i <= maxStarNodeNum)
        end
        self.ui.m_strenStarBG:setVisible(true)
        self.ui.m_skillStrengthNode:setVisible(true)        
        if strenLevel > 0 then           
            --self.ui.m_strengthLabel:setString(_lang_1("139247", string.format(" Lv%d", strenLevel)))    --139247=强化 +{0}
            --self.ui.m_sprNode:setPositionX(self.ui.m_strengthLabel:getContentSize().width + 170)
            self.ui.m_strenStarBG:setPositionX(self.ui.m_sprNode:getPositionX())
            self.ui.m_btn2:setVisible(true)   
            DragonSkillUtils.setProgressTimer(strenLevel,maxStrenLv,maxStarNodeNum,self.ui.m_sprNode)
        else
            if skillLevel >= maxLevel then
                --self.ui.m_strengthLabel:setString(_lang("139246"))
                self.ui.m_skillStrengthNode:setVisible(true)
                self.ui.m_btn2:setVisible(true)
                self.ui.m_sprNode:removeAllChildren()
            end
        end

        local str_strengthen = ""
        local unLockIndex = 0    
        local buffTbl = DragonActiveSkillManager.getInstance():processStrenBuff(skillId) or {}
        if #buffTbl ~= 0 then
            local currentBuff = buffTbl[strenLevel]
            local str_line = ""        
            for k,v in pairs(currentBuff or {}) do
                if k == descDialog then
                    local showPer = string.find(descNum,"%%") and "%" or ""
                    local tmp_descNum = string.gsub(descNum,"%%","")
                    v = string.gsub(v,"%%","")
                    local value = atoi(tmp_descNum) +atoi(v)
                    
                    local skillDesc = DragonController:getDragonSkillDesc(getLang(descDialog), tostring(value)..showPer, skillId)
                    self.ui.m_skillDesc:setString(skillDesc)
                else
                    local skillDesc = string.format("%s%s", str_line, _lang_1(k,tostring(v)))
                    self.ui.m_skillDesc:setString(skillDesc)
                end
            end

            -- if strenLevel < tonumber(boost_level) then
            --     str_line = string.format("%s<s 16><c e69f16ff >%s\n", str_line, getLang("4200014"))
            --     local maxBuff = buffTbl[tonumber(boost_level)]
            --     for k,v in pairs(maxBuff or {}) do
            --         if k == descDialog then
            --             local showPer = string.find(descNum,"%%") and "%" or ""
            --             local tmp_descNum = string.gsub(descNum,"%%","")
            --             v = string.gsub(v,"%%","")
            --             local value = atoi(tmp_descNum) +atoi(v)
            --             str_line = string.format("%s%s\n", str_line, getLang(descDialog, tostring(value)..showPer ))
            --         else
            --             str_line = string.format("%s<s 16><c e69f16ff >%s\n", str_line, _lang_1(k,tostring(v)))
            --         end                               
            --     end
            -- end
            -- strength_desc = strength_desc..str_line
        end
    end
    -- local ifhy_str = IFHyperlinkText:call("create",strength_desc,cc.size(450,0))
    -- if ifhy_str ~= nil then 
    --     self.ui.m_label_base:addChild(ifhy_str)
    --     ifhy_str:setAnchorPoint(cc.p(0,1))
    --     ifhy_str:setTag(tag)
    -- end

    local str = CCCommonUtilsForLua:call("getNameById", skillId).." Lv."..tostring(skillLevel)--..can_strength
    local index = skillInfo and skillInfo:call("getIndex") or 0
    if self.fromModel then index = self.info.index end
    local skillUnlockLevel = DragonController:call("getDragonSkillUnlockLevel", self.dragonUuid, index)
    self.skillNeedLevel = skillUnlockLevel
    local dragonLevel = dragonInfo:call("getLevel")
    if dragonLevel < skillUnlockLevel then
        self.ui.m_skillName:setColor(cc.c3b(137,137,137))
        self.ui.m_lblPower:setColor(cc.c3b(137,137,137))
        self.ui.m_skillDesc:setColor(cc.c3b(137,137,137))
        CCCommonUtilsForLua:call("setButtonTitle",self.ui.m_btn3,getLang("4200150",tostring(skillUnlockLevel)))
    else
        self.ui.m_skillName:setColor(cc.c3b(182,158,119))
        self.ui.m_lblPower:setColor(cc.c3b(246,232,154))
        self.ui.m_skillDesc:setColor(cc.c3b(182,158,119))
    end
    self.ui.m_skillName:setString(str)
    self:callLater()
    
    if isFunOpenByKey("onNostalgicDragon") then 
        self.ui.m_timeLabel:setVisible(false)
    end 
    
end

function DragonSkillTblCell:callLater()
    self.ui.m_iconNode:setScale(0.8)
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.dragonUuid)
    if dragonInfo == nil then
        return
    end
    local dragonLevel = dragonInfo:call("getLevel")

    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.info.uuid)
    if skillInfo == nil and (not self.fromModel) then
        return
    end
    
    local skillItemId = skillInfo and skillInfo:call("getItemId") or self.modelData.skillId
    local pic = CCCommonUtilsForLua:call("getIcon", skillItemId)
    local sf = CCLoadSprite:call("getSF", pic)
    if sf == nil then
        pic = "dragon_skill_1.png"
    end

    local advanced_level = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillItemId, "advanced_level")
    self.ui.m_advancedBg:setVisible(atoi(advanced_level) > 0)
      --品阶背景icon
    DragonSkillUtils.setAdvancedLevelBg(self.ui.m_advancedBg,advanced_level,CCSize(645,215))
    local spr = CCLoadSprite:call("createSprite", pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 99, true)
    local quality = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillItemId, "quality")
    local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", tonumber(quality))
    local sprBg = CCLoadSprite:call("createSprite", colorBg)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 99, true)
    self.sprBg = sprBg
    self.spr = spr
    local index = skillInfo and skillInfo:call("getIndex") or 0
    if self.fromModel then index = self.info.index end

    if self.rootView.curSkill == "" and index == 0 then
        self.rootView.curSkill = self.uuid
        CCSafeNotificationCenter:call("postNotification", "dragonSkillIconCell_selected", CCString:create(self.uuid))
    end

    self.ui.m_unlock:setVisible(false)
    self.ui.m_btn3:setVisible(false)
    self.ui.m_btn1:setVisible(false)
    local skillUnlockLevel = DragonController:call("getDragonSkillUnlockLevel", self.dragonUuid, index)
    self.skillNeedLevel = skillUnlockLevel

    if dragonLevel < skillUnlockLevel then
        self.ui.m_unlock:setVisible(true)
        CCCommonUtilsForLua:call("setSpriteGray", spr, true)
        CCCommonUtilsForLua:call("setSpriteGray", sprBg, true)
        self.ui.m_btnChange:setVisible(false)
        self.ui.m_btn1:setVisible(false)
        self.ui.m_btn2:setVisible(false)
        self.ui.m_btn3:setVisible(true)
    else
        --已解锁
        self.ui.m_btnChange:setVisible(true)
        self.ui.m_btn1:setVisible(not self.ui.m_btn2:isVisible())        
    end
    self.ui.m_foreverNode:setVisible(false)
    if self.m_skillIndex == FOREVER_INDEX then
       self:updateForeverCell()
    end
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_picNode:addChild(sprBg)
    self.ui.m_picNode:addChild(spr)

    -- if self.uuid == self.rootView.curSkill then
    --     self.ui.m_iconNode:setScale(1.0)
    -- end

    -- local parPath = idx == 5 and "DragonSkill_0" or "DragonSkill_1"
    -- local particle = ParticleController:call("createParticle", parPath)
    -- particle:setPosition(cc.p(-2, -2))
    -- particle:setContentSize(CCSize(9999, 9999))
    -- self.ui.m_picNode:addChild(particle)

    --模板技能只让更换
    if self.fromModel then
        if self.modelData and self.modelData.fake then
            self.ui.m_btnChange:setVisible(true)
        end
        
        self.ui.m_btn1:setVisible(false)
        self.ui.m_btn2:setVisible(false)
        self.ui.m_btn3:setVisible(false)

        local size = self.ui.m_btn1:getPreferredSize()
        local x, y = self.ui.m_btn1:getPosition()
        -- self.ui.m_btnChange:setPreferredSize(size)
        self.ui.m_btnChange:setPosition(x, y)
        -- 一键切换不显示激活按钮
        self.ui.m_activeNode:setVisible(false)
    end

    if self:isNostalgicDragon() then 
        self.ui.m_btnChange:setVisible(false)
        self.ui.m_activeNode:setVisible(false)
        self.ui.m_btnInfo:setVisible(false)
    end 
end
function DragonSkillTblCell:isNostalgicDragon()
    return CCCommonUtilsForLua:isFunOpenByKey('onNostalgicDragon')
end 
function DragonSkillTblCell:onEnter()
    registerScriptObserver(self, self.updateStatus, MSG_REFREASH_TOOL_DATA)
end

function DragonSkillTblCell:onExit()
    self:removeScheduler()
    unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
end

function DragonSkillTblCell:updateStatus()
    if self.m_skillIndex == SPECIAL_INDEX then
        self:updateSpecialCell()
    elseif self.m_skillIndex == FOREVER_INDEX then
        self:callLater()
    end
    
end

function DragonSkillTblCell:onTouchBegan(x, y)
end

function DragonSkillTblCell:onTouchMoved(x, y)
end

function DragonSkillTblCell:onTouchEnded(x, y)
end

--替换
function DragonSkillTblCell:onClickChange( )
    -- local view = Drequire("game.NewDragon.NewDragon_V2.DragonSkillUpgradeView_New"):create(self.info, 0)
    -- PopupViewController:call("addPopupView",view)
    local view = Drequire("game.NewDragon.NewDragon_V2.DragonSkillUpgradeView_New"):create(self.info, 0)
    PopupViewController:call("addPopupView",view)
    
end

--升级
function DragonSkillTblCell:onClickLevelUp( )
    DragonManager.openDragonSkillUpgrade(self.info, 1)
end

--强化
function DragonSkillTblCell:onClickStrength(  )
    DragonManager.openDragonSkillUpgrade(self.info, 2)
end

--解锁
function DragonSkillTblCell:onClickUnlock( )
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.dragonUuid)
    if dragonInfo == nil then
        return
    end
    if dragonInfo:call("getState") ~= DragonState.Normal then
        return
    end
    if self.m_skillIndex == FOREVER_INDEX then
       local toolInfo = ToolController:call("getToolInfoForLua", FOREVER_UNLOCK_ITEM)
       if getToolCount(FOREVER_UNLOCK_ITEM) < 1 then
           local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(FOREVER_UNLOCK_ITEM)
            if view then
                PopupViewController:addPopupView(view)
            else
                YesNoDialog:call("show", getLang("E100165"))
            end
            return
        end
        local confirm = function()
            ToolController:call("useTool", FOREVER_UNLOCK_ITEM, 1, true, nil, "", self.dragonUuid)
        end
        YesNoDialog:call("showYesNoFun", getLang("104955", toolInfo:call("getName")), cc.CallFunc:create(confirm), getLang("confirm"), nil, getLang("cancel_btn_label"))
        return
    end
    if CCCommonUtilsForLua:isFunOpenByKey("dragon_upgrade_interface_switch") then -- 新龙升级界面
        view = Drequire("game.NewDragon.NewDragon_V2.DragonInfoView_New"):create({uuid = self.dragonUuid})
        PopupViewController:call("addPopupView",view)
    end
end

return DragonSkillTblCell
