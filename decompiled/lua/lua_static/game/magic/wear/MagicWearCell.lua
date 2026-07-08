local MagicWearCell = class("MagicWearCell", function()
    return cc.Layer:create()
end)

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

local touchDelta = 100
function MagicWearCell:create(idx)
    local ret = MagicWearCell.new()
    Drequire("game.magic.wear.MagicWearCell_ui"):create(ret)
    ret.m_idx = idx
    ret.m_magicWearSkillCellIndex = 1


    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return ret:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return ret:onTouchMoved(x, y)  
        else  
            return ret:onTouchEnded(x, y)  
        end
    end
    ret:setTouchEnabled(true)
    ret:registerScriptTouchHandler(onTouch)
    ret:setSwallowsTouches(false)

    return ret
end

function MagicWearCell:refreshCell(info , idx)
    if nil == info then 
        return
    end
    
    self.m_info = info
    self.m_clickedTag = self.m_info.parent.m_selectedIconIndex
    dump(self.m_info, "MagicWearCell:refreshCell " .. idx)   
    if self.m_info.selected then
        self.ui.m_descNode:setVisible(true)
        self.ui.node_selected:setVisible(true)
        self.ui.node_parent:setPositionY(200)
    else
        self.ui.node_selected:setVisible(false)
        self.ui.m_descNode:setVisible(false)
        self.ui.node_parent:setPositionY(0)
    end
    self:showContentInfo()
    self:refreshTips()
    --name
    self.m_nametxt = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_info.skillBaseId, "name")
    self.m_nametxt = getLang(self.m_nametxt)
    self.ui.txt_titleName:setString(self.m_nametxt)

    --star
    local starNode = self.ui.node_parent:getChildByTag(1)
    local starTxt = tonumber(self.m_info.star)
    for i=1,5 do
        if starTxt >= i then
            starNode:getChildByTag(i):setVisible(true)
        else
            starNode:getChildByTag(i):setVisible(false)
        end
    end

    --icon
    local iconTxt = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_info.skillBaseId, "icon") .. ".png"
    local frame = CCLoadSprite:call("getSF", iconTxt)
    local iconSprite = self.ui.node_parent:getChildByTag(2)
    if frame then
        iconSprite:setSpriteFrame(frame)
    end
    CCCommonUtilsForLua:call("setSpriteGray", iconSprite, not self.m_info.isActived)

    --level
    local levelLabel = self.ui.node_parent:getChildByTag(3)
    levelLabel:setString("Lv." .. self.m_info.level)

    --button
    if self.m_info.wear and tonumber(self.m_info.wear) > 0 then
        if tonumber(self.m_info.wear) == self.m_clickedTag then 
            self.ui.btn_wear:setVisible(false)
            self.ui.btn_off:setVisible(true)
            self.ui.m_objName:setString(getLang("190009")) --卸下
            self.ui.img_selected:setVisible(true)
        else
            self.ui.btn_wear:setVisible(false)
            self.ui.btn_off:setVisible(false)
            self.ui.m_objName:setString(getLang("176673")) --佩戴中
            self.ui.img_selected:setVisible(true)
        end
    else
        self.ui.img_selected:setVisible(false)
        self.ui.btn_wear:setVisible(true)
        self.ui.btn_off:setVisible(false)
        if self.m_info.isActived then
            local slotColor = MagicManager.m_MagicPosColorInfo[tonumber(self.m_info.parent.m_selectedIconIndex)]
            local iconColor = tonumber(CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_info.skillBaseId, "color"))
            if slotColor and iconColor > slotColor then -- 槽位颜色小于等于魔法颜色
                self.ui.btn_wear:setEnabled(false)
            else
                self.ui.btn_wear:setEnabled(true)
            end
            self.ui.m_objName:setString(getLang("176474")) --佩戴
        else
            self.ui.m_objName:setString(getLang("5600222")) --未解锁
            self.ui.btn_wear:setEnabled(false)
        end
    end

    --技能背景读取动态资源
    local iconColor = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_info.skillBaseId, "color")
    local iconPicName = MagicSkillIconBgTag[tonumber(iconColor)]
    if not self.m_info.isActived then
        iconPicName = MagicSkillIconGrayBgTag[tonumber(iconColor)]
    end
    local frame = CCLoadSprite:call("getSF", iconPicName)
    if frame then
        self.ui.img_skillIconBg:setSpriteFrame(frame)
    end

    --cd time
    self.m_countLeftTime = 0
    if MagicManager.m_EffectCDTbl and MagicManager.m_EffectCDTbl[self.m_info.output_type] and MagicManager.m_EffectCDTbl[self.m_info.output_type] ~= "0" then
        local now = GlobalData:call("getTimeStamp")
        self.m_countLeftTime = tonumber(MagicManager.m_EffectCDTbl[self.m_info.output_type]) - now
        if self.m_cdScheduleId then
            self:getScheduler():unscheduleScriptEntry(self.m_cdScheduleId)
        end
        self:updateLeftTime()
        self.m_cdScheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateLeftTime() end, 1, false)
    end

    MagicManager.setAwakeLv(self.ui.m_awakeNode, self.ui.m_awakeBgSpr, self.ui.m_awakeLvSpr, self.m_info.awaken, 0.6, true)
end

function MagicWearCell:updateLeftTime(  )
    if self.m_countLeftTime > 0 then
        self.m_countLeftTime = self.m_countLeftTime - 1
        local finalStr = self.m_nametxt .. "\n" .. "\n" .. getLang("105462", CC_SECTOA(self.m_countLeftTime))
        self.ui.txt_titleName:setString(finalStr)
    else
        if self.m_cdScheduleId then
            self:getScheduler():unscheduleScriptEntry(self.m_cdScheduleId)
        end
        self.ui.txt_titleName:setString(self.m_nametxt)
    end 
end

function MagicWearCell:onWearClick(  )
    --发送消息
    CCSafeNotificationCenter:call("postNotification","guide_index_change", CCString:create("Magic_Wear_wear"))
    local dict = CCDictionary:create() 
    dict:setObject(CCString:create(self.m_info.skillBaseId), "MagicWearCellSkillId")
    dict:setObject(CCString:create(self.m_info.type), "MagicWearCellSkillType")
    dict:setObject(CCString:create("1"), "MagicButtonClicked")

    CCSafeNotificationCenter:postNotification("magic.wear.skillClicked", dict)
end

function MagicWearCell:onOffClick(  )
    --发送消息
    local dict = CCDictionary:create() 
    dict:setObject(CCString:create(self.m_info.skillBaseId), "MagicWearCellSkillId")
    dict:setObject(CCString:create(self.m_info.type), "MagicWearCellSkillType")
    dict:setObject(CCString:create("2"), "MagicButtonClicked")
    CCSafeNotificationCenter:postNotification("magic.wear.skillClicked", dict)
    -- MagicManager.takeOffSkill(self.m_info.skillBaseId)
end

function MagicWearCell:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_touchNode, x, y) then
        self.m_touchType = 1
        self.m_startTouchPt = cc.p(x, y)
        self.m_info.parent.lock_tbl_skill = true
        return true
    end
end

function MagicWearCell:onTouchMoved(x, y)
    -- Dprint("cjy onTouchMoved")
    --     Dprint("cjy ccpSquareDistance(self.m_startTouchPt, cc.p(x, y)) ", ccpSquareDistance(self.m_startTouchPt, cc.p(x, y)))
    if self.m_touchType == 1 then
        if ccpSquareDistance(self.m_startTouchPt, cc.p(x, y)) > touchDelta then
            self.m_touchType = 0
        end
    end
end

function MagicWearCell:onTouchEnded(x, y)
    self.m_info.parent.lock_tbl_skill = false
    if self.m_touchType == 0 then
        return
    end
    if 1 == self.m_touchType and isTouchInside(self.ui.m_touchNode, x, y) and not self.m_info.selected then
        self.ui.node_selected:setVisible(true)
        self.m_info.selected = true
    else
        self.ui.node_selected:setVisible(false)       
        self.m_info.selected = false
    end    
    --发送消息
    local dict = CCDictionary:create() 
    dict:setObject(CCString:create(self.m_info.skillBaseId), "MagicWearCellSkillId")
    dict:setObject(CCString:create(self.m_info.type), "MagicWearCellSkillType")
    CCSafeNotificationCenter:postNotification("magic.wear.skillClicked", dict)
end

function MagicWearCell:onEnter()
    Dprint("MagicWearCell:onEnter")
    registerScriptObserver(self, self.refreshStatus, "magic.skill.refresh")
    registerScriptObserver(self, self.refreshClickState, "magic.wear.skillClicked")
    registerScriptObserver(self, self.titleClickedCB, "magic.wear.iconClicked")
end

function MagicWearCell:onExit()
    Dprint("MagicWearCell:onExit")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "magic.skill.refresh")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "magic.wear.skillClicked")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "magic.wear.iconClicked")
    if self.m_cdScheduleId ~= nil then
        self:getScheduler():unscheduleScriptEntry(self.m_cdScheduleId)
    end 
end

function MagicWearCell:refreshStatus( dict )
    local iconColor = tonumber(CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_info.skillBaseId, "color"))
    if iconColor >= 1 then 
        
    end
end

function MagicWearCell:titleClickedCB( dict )
    local tbl = dictToLuaTable(dict)
    if tbl.MagicWearIconSkillId and tbl.MagicWearIconTag then
        self.m_clickedTag = tonumber(tbl.MagicWearIconTag)
        self:refreshTips()
    end
end

function MagicWearCell:refreshBtn(  )
    
end

function MagicWearCell:refreshTips(  )
    local slotColor = MagicManager.m_MagicPosColorInfo[tonumber(self.m_clickedTag)]
    local iconColor = tonumber(CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_info.skillBaseId, "color"))
    if (slotColor and iconColor > slotColor) or slotColor == nil then -- 槽位颜色小于等于魔法颜色
        self.ui.m_tipNode:setVisible(true)
        local colorDialog = 119043 + iconColor
        self.ui.m_statusLabel:setString(getLang("176664", getLang(tostring(colorDialog))))
        self.ui.m_statusLabel:setColor(cc.c3b(255, 0, 0))
    else -- 槽位颜色大于等于魔法颜色
        self.ui.m_tipNode:setVisible(false)
        self.ui.m_statusLabel:setString("")
        self.ui.m_statusLabel:setColor(cc.c3b(255, 255, 255))
    end
end

function MagicWearCell:refreshClickState( dict )
    -- local tbl = dictToLuaTable(dict)
    -- if tbl.MagicWearCellSkillId then
    --     if tonumber(tbl.MagicWearCellSkillId) ~= tonumber(self.m_info.skillBaseId) then
    --         self.ui.node_selected:setVisible(false)
    --     else
    --         self.ui.node_selected:setVisible(true)
    --     end
    -- end
end

function MagicWearCell:showContentInfo()
    --content
    -- local magic_star = CCCommonUtilsForLua:getGroupByKey("magic_star")
    local starDesc = ""
    local starValue = ""
    local tempStarContent = ""
    -- value="1;1|2;2|3;3|4;4|5;5"
    --176460=被动技能：攻击玩家城堡时，我方行军速度提升{0}倍，所有士兵攻击速度提升{1}%，攻击伤害提升{2}%（需佩戴才可生效）
    -- for k,v in ipairs4ScatteredT(magic_star) do
    --     if tonumber(v.skill_id) == tonumber(self.m_info.skillBaseId) and atoi(v.star) == atoi(self.m_info.star) then
    --         starDesc = v.description
    --         starValue = v.value
    --         break
    --     end
    -- end

    local config = MagicManager:getMagicStarCfgByIDAndStar(self.m_info.skillBaseId, self.m_info.star)
    if config then
        starDesc = config.description
        starValue = config.value
    end

    local starNowValueTbl = string.split(starValue, ";")
    tempStarContent = getLang(starDesc, starNowValueTbl[1], starNowValueTbl[2], starNowValueTbl[3], starNowValueTbl[4], starNowValueTbl[5])
    --176596=（需佩戴可生效）
    self.ui.m_contentTxt:setString(tempStarContent .. getLang("176596"))
    --被选中的描述变绿色，否则灰色
    self.ui.m_contentTxt:setColor(cc.c3b(222, 222, 222))
    Dprint("self.m_info.skillBaseId ", self.m_info.skillBaseId)
    if self.m_info.isActived then
        self.ui.m_contentTxt:setColor(cc.c3b(132, 233, 170))
        --176597=（已激活）
        self.ui.m_contentTxt:setString(tempStarContent .. getLang("176597"))
    end

end

return MagicWearCell