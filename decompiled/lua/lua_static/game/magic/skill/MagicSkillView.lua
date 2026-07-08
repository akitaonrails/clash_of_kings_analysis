local MagicManager = require("game.magic.MagicManager")

MagicSkillView = class("MagicSkillView", function()
    return PopupBaseView:create()
end)
MagicSkillView.__index = MagicSkillView

local MagicBookTitleTag = {
    Bing = 0,       -- 冰
    Huo = 1,      -- 火
    Feng = 2,       -- 风
    Guang = 3,       -- 光
    An = 4,       -- 暗
}

local MagicSkillIconBgTag = {
    [1] = "skillIconBg_lv.png", --lv
    [2] = "skillIconBg_lan.png", --lan
    [3] = "skillIconBg_zi.png", --zi
    [4] = "skillIconBg_cheng.png", --cheng
    [5] = "skillIconBg_huang.png", --huang
}

local MagicSkillIconGrayBgTag = {
    [1] = "skillIconBg_lv_1.png", --lv
    [2] = "skillIconBg_lan_1.png", --lan
    [3] = "skillIconBg_zi_1.png", --zi
    [4] = "skillIconBg_cheng_1.png", --cheng
    [5] = "skillIconBg_huang_1.png", --huang
}

local MagicBookJumpTag = {
    Bag = 0,       -- 背包
    Atlas = 1,      -- 图鉴
    Wear = 2,       -- 穿戴
}

local MagicBookTitleNameTag = {
    [0] = "176421", 
    [1] = "176422",
    [2] = "176423",
    [3] = "176424",
    [4] = "176425",
}

------------------------------------------ MagicSkillView：主界面 Start --------------------------------------------
function MagicSkillView:create(skillId)
    local view = MagicSkillView.new()
    Drequire("game.magic.skill.MagicSkillView_ui"):create(view, 1)

    if view:initView(skillId) == false then
        return nil
    end
    return view
end

function MagicSkillView:initView(skillId)
    -- if DynamicResourceController2:call("checkDynamicResource", "avatar_icon") == false then
    --     -- E100091=领主大人，资源下载中，请稍后尝试操作。
    --     CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
    --     return false
    -- end
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "magic_face")
    CCLoadSprite:call("loadDynamicResourceByName", "equipment")
    CCLoadSprite:call("doResourceByCommonIndex", 310, true)
    
    Dprint("MagicSkillView:initView")
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.m_skillId = skillId

    --name
    local nametxt = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "name")
    self.ui.m_skillNameTxt:setString(getLang(nametxt))

    --icon
    local iconTxt = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "icon") .. ".png"
    local frame = CCLoadSprite:call("getSF", iconTxt)
    if frame then
        self.ui.m_iconSprite:setSpriteFrame(frame)
    end
    
    return true
end

-- 刷新界面
function MagicSkillView:refreshSkillView()
    self.m_info = MagicManager.m_skillTbl[self.m_skillId]
    -- dump(self.m_info, "MagicSkillView:initView(tbl)", 10)

    self.ui.m_titleTxt:setString(getLang(MagicBookTitleNameTag[tonumber(self.m_info.type) - 1]))

    --star
    for i=1,5 do
        if tonumber(self.m_info.star) >= i then
            self.ui.node_star:getChildByTag(i):setVisible(true)
        else
            self.ui.node_star:getChildByTag(i):setVisible(false)
        end
    end

    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_iconSprite, not self.m_info.isActived)

    -- level
    self.ui.m_objName:setString(self.m_info.level)

    --content
    self.ui.m_title2Txt:setString(getLang("119056"))
    local desc = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "desc")
    -- local magic_star = CCCommonUtilsForLua:getGroupByKey("magic_star")
    local starDesc = ""
    local starValue = ""
    local tempStarContent = ""
    -- value="1;1|2;2|3;3|4;4|5;5"
    --176460=被动技能：攻击玩家城堡时，我方行军速度提升{0}倍，所有士兵攻击速度提升{1}%，攻击伤害提升{2}%（需佩戴才可生效）
    -- for k,v in ipairs4ScatteredT(magic_star) do
    --     if tonumber(v.skill_id) == tonumber(self.m_skillId) and atoi(v.star) == atoi(self.m_info.star) then
    --         starDesc = v.description
    --         starValue = v.value
    --         break
    --     end
    -- end

    local config = MagicManager:getMagicStarCfgByIDAndStar(self.m_skillId, self.m_info.star)
    if config then
        starDesc = config.description
        starValue = config.value
    end

    local starNowValueTbl = string.split(starValue, ";")
    tempStarContent = getLang(starDesc, starNowValueTbl[1], starNowValueTbl[2], starNowValueTbl[3], starNowValueTbl[4], starNowValueTbl[5])
    tempStarContent = tempStarContent .. "\n" .. getLang(desc)
    --176596=（需佩戴可生效）
    if MagicManager.m_skillTbl[self.m_skillId] and MagicManager.m_skillTbl[self.m_skillId].wear and tonumber(MagicManager.m_skillTbl[self.m_skillId].wear) > 0 then
        --176597=（已激活）
        self.ui.m_titleTabTxt:setString(tempStarContent .. getLang("176597"))
    else
        self.ui.m_titleTabTxt:setString(tempStarContent .. getLang("176596"))
    end

    --content 2
    local cellContentTbl = {}
    local finalAllEffect = ""
    local finalAllEffectTbl = {}
    local needEffectStr = ""
    local allEffect = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "effect")
    if not self.m_info.isActived then
        --未激活
        local nowLevelId = tonumber(self.m_skillId) + tonumber(self.m_info.level)
        local effect_id = CCCommonUtilsForLua:getPropByIdGroup("magic_level", tostring(nowLevelId), "effect_id")
        local valueContent = CCCommonUtilsForLua:getPropByIdGroup("magic_level", tostring(nowLevelId), "value")
        -- effect_id="1011;1012|1037;1038" description="176572|176579" type="1" value="0.1|0.1"
        local valueTbl = string.split(valueContent, "|")
        local effect_id_tbl = string.split(effect_id, "|")
        local tempFinalEffect = {}
        for i,v in ipairs(effect_id_tbl) do
            local tempTbl = string.split(v, ";")
            for a,b in pairs(tempTbl) do
                tempFinalEffect[b] = valueTbl[i]
            end
        end
        for k,v in pairs(tempFinalEffect) do
            needEffectStr = needEffectStr .. k .. ";" .. v .. "|"
        end
    else
        needEffectStr = self.m_info.allSkillValue
    end

    local effect_awake = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "effect_awake")
    local useAwakenEffect = self.m_info.awaken > 0 and effect_awake ~= "" and #string.split(allEffect, "|") == #string.split(effect_awake, "|")
    if useAwakenEffect then
        allEffect = effect_awake
    end

    local allEffectTb = string.split(allEffect, "|")
    local finalEffectTbl = {}
    for k,v in pairs(allEffectTb) do
        local tempTbl = string.split(v, ";")
        finalEffectTbl[tempTbl[1]] = "0"
        finalAllEffectTbl[tempTbl[1]] = tempTbl[2]
        if useAwakenEffect and self.m_info.awaken > 1 then
            finalAllEffectTbl[tempTbl[1]] = tempTbl[3]
        end
    end
    for k,v in pairs(finalEffectTbl) do
        finalAllEffect = finalAllEffect .. k .. ";" .. v .. "|"
    end
    finalAllEffect = finalAllEffect .. needEffectStr
    local tempSkillTbl = string.split(finalAllEffect, "|")
    local allSkillTbl = {}
    for k,v in pairs(tempSkillTbl) do
        -- "1011;0.8"
        local tempTbl = string.split(v, ";")
        allSkillTbl[tempTbl[1]] = tempTbl[2]
    end
    for k,v in ipairs(MagicManager.m_magicDetailsSortTbl) do
        local effectTbl = string.split(v.effect, ";")
        local effectValue = 0
        local effectMax = 0
        local isPass = false
        if effectTbl[1] and effectTbl[2] and allSkillTbl[effectTbl[1]] and allSkillTbl[effectTbl[2]] then
            local effect1 = allSkillTbl[effectTbl[1]]
            local effect2 = allSkillTbl[effectTbl[2]]
            effectValue = math.max(tonumber(effect1), tonumber(effect2))
            effectMax = math.max(tonumber(finalAllEffectTbl[effectTbl[1]]), tonumber(finalAllEffectTbl[effectTbl[2]]))
        elseif effectTbl[1] and allSkillTbl[effectTbl[1]] then
            effectValue = tonumber(allSkillTbl[effectTbl[1]])
            effectMax = tonumber(finalAllEffectTbl[effectTbl[1]])
        else
            isPass = true
        end
        if not isPass and effectValue >= 0 then
            effectMax = string.format('%.1f',effectMax)
            effectValue = string.format('%.1f',effectValue)
            local oneCellContentTbl = {}
            table.insert(oneCellContentTbl, v.description)
            if tonumber(v.type) == 1 then
                table.insert(oneCellContentTbl, effectValue .. "%")
                table.insert(oneCellContentTbl, effectMax .. "%")
            else
                table.insert(oneCellContentTbl, effectValue)
                table.insert(oneCellContentTbl, effectMax)
            end
            table.insert(oneCellContentTbl, "single")
            table.insert(oneCellContentTbl, self.m_info.isActived)
            table.insert(cellContentTbl, oneCellContentTbl)
        end
    end

    self.ui:setTableViewDataSource('tbl_skill', cellContentTbl)
    dump(cellContentTbl, "cellContentTblcellContentTblcellContentTbl")

    --button
    --self.ui.m_starUpLabel:setString(getLang("169833"))
    self.ui.m_starUpLabel:setString("")
    self.ui.m_nodeStarUP:setVisible(true)
    self.ui.m_lbUPDesc:setString(getLang("176469"))
    local goodsId = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "item_id")
    local nextconfig = MagicManager:getMagicStarCfgByIDAndStar(self.m_skillId, atoi(self.m_info.star) + 1)
    local need = nextconfig and tonumber(nextconfig.num) or 0
    self.ui.m_lbStarNeed:setString(CC_ITOA_2K(getToolCount(goodsId)) .. "/" .. CC_CMDITOA(need))
    CCCommonUtilsForLua:call("createGoodsIcon", tonumber(goodsId), self.ui.m_nodeNeedPic, CCSizeMake(40, 40))

    self.ui.m_levelUpLabel:setString(getLang("102270"))
    self.ui.btn_level:setEnabled(true)
    self.ui.btn_star:setEnabled(true)


    self.m_iconColor = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "color")

    if not self.m_info.isActived then
        --未激活
        self.ui.node_active:setVisible(true)
        self.ui.node_up:setVisible(false)

        self.ui.txt_buttonContent:setString(getLang("146314"))
        local goodsId = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "item_id")
        local tinfo = ToolController:call("getToolInfoForLua", tonumber(goodsId))
        if tinfo == nil then
            return
        end
        local needNum = tonumber(CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "num"))
        local count = tinfo:call("getCNT")
        self.ui.txt_needNum:setString(CC_ITOA_2K(count) .. "/" .. CC_CMDITOA(needNum))
        CCCommonUtilsForLua:call("createGoodsIcon", tonumber(goodsId), self.ui.node_needImg, CCSizeMake(40, 40))

        if count >= needNum then
            self.ui.btn_active:setEnabled(true)
        else
            self.ui.btn_active:setEnabled(false)
        end
        
        --技能背景读取动态资源
        local iconPicName = MagicSkillIconGrayBgTag[tonumber(self.m_iconColor)]
        local frame = CCLoadSprite:call("getSF", iconPicName)
        if frame then
            self.ui.img_skillIconBg:setSpriteFrame(frame)
        end
    else
        --已激活
        self.ui.node_active:setVisible(false)
        self.ui.node_up:setVisible(true)
        --显示最大等级、星级
        if MagicManager.m_magic_skill and MagicManager.m_magic_skill.k10 then
            local maxTbl = string.split(MagicManager.m_magic_skill.k10, "|")
            if maxTbl and #maxTbl == 2 then
                if tonumber(self.m_info.level) >= tonumber(maxTbl[1]) then
                    self.ui.m_levelUpLabel:setString(getLang("102270") .. "(max)")
                    self.ui.btn_level:setEnabled(false)

                    -- 觉醒
                    self:updateAwakenBtn()
                end
                if tonumber(self.m_info.star) >= tonumber(maxTbl[2]) then
                    self.ui.m_starUpLabel:setString(getLang("169833") .. "(max)")
                    self.ui.btn_star:setEnabled(false)
                    self.ui.m_nodeStarUP:setVisible(false)
                end
            end
        end

        --技能背景读取动态资源
        local iconPicName = MagicSkillIconBgTag[tonumber(self.m_iconColor)]
        local frame = CCLoadSprite:call("getSF", iconPicName)
        if frame then
            self.ui.img_skillIconBg:setSpriteFrame(frame)
        end
    end

    --红点提示
    self.ui.node_active:getChildByTag(1):setVisible(false)
    self.ui.node_up:getChildByTag(1):setVisible(false)
    self.ui.node_up:getChildByTag(2):setVisible(false)
    self.ui.spr_awaken:setVisible(false)
    if MagicManager.m_tipsSkillTbl[tostring(self.m_info.type)] and MagicManager.m_tipsSkillTbl[tostring(self.m_info.type)][tostring(self.m_skillId)] then
        local tempTbl = MagicManager.m_tipsSkillTbl[tostring(self.m_info.type)][tostring(self.m_skillId)]
        -- 激活按钮
        if self.ui.node_active:isVisible() then
            local tempSpr = self.ui.node_active:getChildByTag(1)
            if tempTbl["checkCanActiveById"] then
                tempSpr:setVisible(true)
            end
        elseif self.ui.node_up:isVisible() then
            -- local tempSpr = self.ui.node_up:getChildByTag(1)
            local tempSpr2 = self.ui.node_up:getChildByTag(2)
            -- if tempTbl["checkCanUpLevelById"] then
            --     tempSpr:setVisible(true)
            -- end
            if tempTbl["checkCanUpStarById"] then
                tempSpr2:setVisible(true)
            end
            if self.ui.m_nodeAwakenUP:isVisible() and tempTbl["checkCanAwakenById"] then
                self.ui.spr_awaken:setVisible(true)
            end

        end
    end 

    MagicManager.setAwakeLv(self.ui.m_awakeNode, self.ui.m_awakeBgSpr, self.ui.m_awakeLvSpr, self.m_info.awaken, 0.8, true)
end

function MagicSkillView:onLevelUpClick(  )
    -- MagicManager.upLevelSkill(self.m_skillId, "211418", 1)
    CCSafeNotificationCenter:call("postNotification","guide_index_change", CCString:create("Magic_Skill_upLevel"))
    local view = Drequire("game.magic.skill.MagicSkillUpLevelPopView"):create(self.m_skillId)
    PopupViewController:addPopupView(view)
end

function MagicSkillView:onStarUpClick(  )
    CCSafeNotificationCenter:call("postNotification","guide_index_change", CCString:create("Magic_Skill_upStar"))
    local view = Drequire("game.magic.skill.MagicSkillUpStarPopView"):create(self.m_skillId)
    PopupViewController:addPopupView(view)
end

function MagicSkillView:onActiveClick(  )
    CCSafeNotificationCenter:call("postNotification","guide_index_change", CCString:create("Magic_Skill_active"))
    local view = Drequire("game.magic.skill.MagicSkillActivePopView"):create(self.m_skillId)
    PopupViewController:addPopupView(view)
end

function MagicSkillView:onClickInformation(  )
    --增加获取途径跳转
    Dprint("self.m_iconColor ", self.m_iconColor)
    MagicManager.getStaffMethodById(self.m_iconColor, self.m_skillId)
end

function MagicSkillView:onEnter()
    self:call("showCloseBtn", true)
    registerScriptObserver(self, self.refreshSkillView, "magic.skill.refresh")
    self:refreshSkillView()
    registerScriptObserver(self, self.refreshSkillView, MSG_REFREASH_TOOL_DATA)
end

function MagicSkillView:onExit()
    self:call("showCloseBtn", false)
    CCSafeNotificationCenter:unregisterScriptObserver(self, "magic.skill.refresh")
    unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
end

function MagicSkillView:getGuideNode(key)
    if key == "Magic_Skill_active" then -- 激活
        return self.ui.btn_active
    elseif key == "Magic_Skill_upLevel" then -- 升级
        return self.ui.btn_level
    elseif key == "Magic_Skill_upStar" then -- 升星
        return self.ui.btn_star    
    end
end

-- 觉醒
function MagicSkillView:updateAwakenBtn()
    if CCCommonUtilsForLua:isFunOpenByKey("magic_level_max50") then
        if MagicManager.m_magic_skill.k15 then
            local maxTbl = string.split(MagicManager.m_magic_skill.k15, ";")
            if self.m_info.awaken == 0 
            or (self.m_info.awaken == 1 
                and atoi(self.m_info.level) >= atoi(maxTbl[1])) then
                    self.ui.m_nodeAwakenUP:setVisible(true)
                    self.ui.m_levelUpLabel:setVisible(false)
                    self.ui.btn_level:setVisible(false)
                    local goodsId, need = MagicManager.getAwakenNeedItem(self.m_skillId, self.m_info.awaken + 1)
                    self.ui.m_lbAwakenNeed:setString(CC_ITOA_2K(getToolCount(goodsId)) .. "/" .. CC_CMDITOA(need))
                    CCCommonUtilsForLua:call("createGoodsIcon", tonumber(goodsId), self.ui.m_nodeAwakenNeedPic, CCSizeMake(40, 40))
            elseif (self.m_info.awaken == 1 
                        and atoi(self.m_info.level) < atoi(maxTbl[1]))
                    or (self.m_info.awaken == 2 
                        and atoi(self.m_info.level) < atoi(maxTbl[2])) then
                            self.ui.m_levelUpLabel:setString(getLang("102270"))
                            self.ui.btn_level:setEnabled(true)
                            self.ui.m_nodeAwakenUP:setVisible(false)
                            self.ui.m_levelUpLabel:setVisible(true)
                            self.ui.btn_level:setVisible(true)
            end
        end
    end
end

function MagicSkillView:onAwakenClick(  )
    local view = Drequire("game.magic.skill.MagicSkillUpAwakenPopView"):create(self.m_skillId)
    PopupViewController:addPopupView(view)
end

function MagicSkillView:onClickAwakenInformation(  )
    --增加获取途径跳转
    MagicManager.getStaffMethodById(self.m_iconColor, self.m_skillId)
end

return MagicSkillView