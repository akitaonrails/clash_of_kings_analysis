--[[
    QuickEquipmentDetailMagicView_v2020
    一键换装 - 魔法
]]

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

local MagicManager = require("game.magic.MagicManager")

local QuickEquipmentDetailMagicView_v2020 = class("QuickEquipmentDetailMagicView_v2020", cc.Layer)

local MagicWearTitleTag = {
    Bing  = 0, -- 冰
    Huo   = 1, -- 火
    Feng  = 2, -- 风
    Guang = 3, -- 光
    An    = 4, -- 暗
}

local SlotBg = {
    [1] = "magicSlotBg_1.png",
    [2] = "magicSlotBg_2.png",
    [3] = "magicSlotBg_3.png",
    [4] = "magicSlotBg_4.png",
    [5] = "magicSlotBg_5.png",
}

function QuickEquipmentDetailMagicView_v2020:create(params)
    local view = QuickEquipmentDetailMagicView_v2020.new()
    Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailMagicView_v2020_ui"):create(view, 0, params.viewSize)
    if view:initView(params) == false then
        return nil
    end
    return view
end

function QuickEquipmentDetailMagicView_v2020:initView(params)
    CCLoadSprite:call("loadDynamicResourceByName", "magic_face")
    CCLoadSprite:call("loadDynamicResourceByName", "science")

    self.saveBtn = params.saveBtn
    self:setPositionY(params.viewSize.height)

    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.ui.tbl_tab:setTouchEnabled(false)
    self.ui.tbl_icon:setTouchEnabled(false) -- 开放更多后，放开可滑动限制
    self.ui.tbl_tab:setZOrder(-999)
    self.ui.layer_color:setZOrder(-1000)
    self.m_unlockItemId = "214738"

    return true
end

function QuickEquipmentDetailMagicView_v2020:onShow()
    self:refreshView()
    self.saveBtn:setEnabled(false)
end

function QuickEquipmentDetailMagicView_v2020:checkChanged()
    local currentMagic = QuickEquipmentController_v2020.getInstance().m_magicWearInfo
    local settingMagic = QuickEquipmentController_v2020.getInstance():getSettingMagic() or {}

    local noChange = true
    for key, value in pairs(currentMagic) do
        local settingSkill = settingMagic[key]
        if not settingSkill and atoi(value.magicId) > 0 then
            noChange = false
            break
        elseif settingSkill and settingSkill ~= value.magicId then
            noChange = false
            break
        end
    end
    return not noChange
end

function QuickEquipmentDetailMagicView_v2020:refreshView()
    self.m_selectedType = 1
    self.m_selectedIconIndex = 1
    QuickEquipmentController_v2020.getInstance():initMagicWearInfo()
    self:refreshTop()
    self:refreshSkillViewData()
    self:refreshTab()
    self.select_index = 1
end

function QuickEquipmentDetailMagicView_v2020:reset()
    self:refreshView()
    if self:checkChanged() then
        self.saveBtn:setEnabled(true)
    end
end

function QuickEquipmentDetailMagicView_v2020:saveData()
    if self:checkChanged() then
        QuickEquipmentController_v2020.getInstance():saveMagicData(self.selFormation)
        self.saveBtn:setEnabled(false)
    end
end

function QuickEquipmentDetailMagicView_v2020:refreshInfo(  )
    self:removeWaitInterface()
    self:refreshTop()
    self:refreshSkillViewData()
    self:refreshTab()
    self:refreshContent(self.m_selectedSkillId)
end

function QuickEquipmentDetailMagicView_v2020:refreshTab()
    --刷新标签
    local tabTbl = {}
    for i=1,5 do
        local tempTbl = {}
        tempTbl["selectedType"] = self.m_selectedType
        tempTbl["skillType"] = i
        table.insert(tabTbl, tempTbl)
    end
    self.ui:setTableViewDataSource('tbl_tab', tabTbl)
end

--TODO
--这里应该不需要了
function QuickEquipmentDetailMagicView_v2020:refreshContent(skillId)

end

function QuickEquipmentDetailMagicView_v2020:refreshTop( )
    -- 解析是否可解锁
    -- <ItemSpec id="magic_skill" k13="1;1;0|2;2;0|3;2;3|4;2;3" k14="1;0;0;0|2;1;214460;1|3;2;0;10"/>
    --      k13="1;1;0|2;2;0|3;2;3|4;2;3"       槽位1；条件1；没意义|槽位2；条件2；没意义|槽位3；条件2；条件3|槽位4；条件2；条件3
    --      k14="1;0;0;0|2;1;214460;1|3;2;0;10" 条件1；无意义；无意义；无意义|条件2；需求道具；道具ID；道具数量|条件3；VIP/SVIP；无意义；10代表VIP等级10，20代表SVIP等级10 

    if not self.m_wearUnlockInfo  then
        self.m_wearUnlockInfo = {}
        if MagicManager.m_magic_skill.k13 and MagicManager.m_magic_skill.k14 then
            local wearIndexTbl = string.split(MagicManager.m_magic_skill.k13, "|")
            local wearUnlockTbl = string.split(MagicManager.m_magic_skill.k14, "|")
            if wearIndexTbl and wearUnlockTbl then
                for i,v in ipairs(wearIndexTbl) do
                    local tempWearTbl = {}
                    tempWearTbl.index = i -- 槽位index
                    local tempUnLockTbl = string.split(v, ";") -- 3;2;3
                    if tempUnLockTbl and #tempUnLockTbl >= 3 then
                        for a,b in ipairs(tempUnLockTbl) do
                            if a ~= 1 then -- 第一个是槽位id
                                if tonumber(b) ~= 0 then -- 0代表无意义
                                    tempWearTbl.unLockInfo = wearUnlockTbl[tonumber(b)]
                                end
                            end
                        end
                    end
                    table.insert(self.m_wearUnlockInfo, tempWearTbl)
                end
            end
        end
    end

    -- top
    local wareSkillIds = {}
    for index, value in pairs(QuickEquipmentController_v2020.getInstance().m_magicWearInfo) do
        wareSkillIds[value.magicId] = index
    end

    self.m_wearTbl = {}
    for k,v in pairs(MagicManager.m_skillTbl) do
        v.virtualWear = v.ware == "-1" and -1 or 0
        if wareSkillIds[k] then
            v.virtualWear = wareSkillIds[k]
            table.insert(self.m_wearTbl, v)
        end
    end

    if self.m_wearTbl then -- 代表佩戴的信息，为空则没有佩戴或者锁定状态
        function sortById(a,b)
            return wareSkillIds[a.skillBaseId] < wareSkillIds[b.skillBaseId]
        end
        table.sort( self.m_wearTbl, sortById )
    end

    --填充4个开放佩戴
    local allIconTbl = string.split(MagicManager.m_magic_skill.k9, "|")
    if allIconTbl and #allIconTbl == 2 then
        self.m_allWearTbl = {} -- 代表所有佩戴tbl信息，wear=-1代表锁定，0代表空置，1、2、3代表位置
        local allIconNum = tonumber(allIconTbl[2])
        local allIconOpenNum = tonumber(allIconTbl[1])
        for i=1,allIconNum do
            local tempTbl = {}
            if i <= allIconOpenNum then
                tempTbl["virtualWear"] = 0
            else
                tempTbl["virtualWear"] = -1
            end
            tempTbl["selectedIconIndex"] = self.m_selectedIconIndex
            if self.m_wearUnlockInfo[i] then
                tempTbl.unLockInfo = self.m_wearUnlockInfo[i]
            end
            table.insert(self.m_allWearTbl, tempTbl)
        end
        for i,v in ipairs(self.m_wearTbl) do
            if v.virtualWear and tonumber(v.virtualWear) > 0 then
                self.m_allWearTbl[tonumber(v.virtualWear)] = v
                self.m_allWearTbl[tonumber(v.virtualWear)].selectedIconIndex = self.m_selectedIconIndex
                if self.m_wearUnlockInfo[i] then
                    self.m_allWearTbl[tonumber(v.virtualWear)].unLockInfo = self.m_wearUnlockInfo[i]
                end
            end
        end
        self.ui:setTableViewDataSource('tbl_icon', self.m_allWearTbl)
    end
end

function QuickEquipmentDetailMagicView_v2020:refreshSkillViewData(  )
    -- 刷新当前魔法列表 m_selectedSkillTbl
    self.m_selectedSkillTbl = {} -- 当前选中状态的列表
    for k,v in pairs(MagicManager.m_skillTbl) do
        if self.m_selectedType == tonumber(v.type) then
            v.selected = false
            v.parent = self
            v.selectTag = self.m_selectedIconIndex
            if v.isActived then
                table.insert(self.m_selectedSkillTbl, v)
            end
        end
    end

    if self.m_selectedSkillTbl then
        --排序
        function sortById(a,b)
            return tonumber(a.skillBaseId) < tonumber(b.skillBaseId)
        end
        table.sort( self.m_selectedSkillTbl, sortById )
    end

    local cellSizeForTable = function(tab, idx)
		return self:cellSizeForSkillTable(tab, idx)
    end
    self.ui.tbl_skill:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    -- middle
    self.ui:setTableViewDataSource('tbl_skill', self.m_selectedSkillTbl)
  
end

function QuickEquipmentDetailMagicView_v2020:cellSizeForSkillTable(tab, idx)
    local index = idx + 1
    if self.m_selectedSkillTbl[index].selected == true then
        return 616,306
    else
        return 616,106
    end   
end

function QuickEquipmentDetailMagicView_v2020:oldCellSizeForSkillTable(tab, idx)
    local index = idx + 1
    if self.m_selectedSkillTbl[index].selected ~= true then
        return 616,306
    else
        return 616,106
    end   
end

-- 刷新界面
function QuickEquipmentDetailMagicView_v2020:titleClickedCB(dict)
    local tbl = dictToLuaTable(dict)
    if tbl.MagicWearTitleTag then
        --页签
        self.m_selectedType = tonumber(tbl.MagicWearTitleTag)
        self:refreshSkillViewData()
        self.m_selectedSkillId = ""
        self:refreshContent(self.m_selectedSkillId)
    elseif tbl.MagicWearIconSkillId and tbl.MagicWearIconTag then
        --佩戴框
        self.m_selectedIconIndex = tonumber(tbl.MagicWearIconTag) 
        self.m_selectedIconId = tbl.MagicWearIconSkillId
        self:refreshSkillViewData()
    elseif tbl.MagicWearCellSkillId and tbl.MagicWearCellSkillType then
        -- 技能cell
        --刷新描述
        local index = tonumber(self.m_selectedIconIndex)
        if QuickEquipmentController_v2020.getInstance().m_magicWearInfo[index] 
            and QuickEquipmentController_v2020.getInstance().m_magicWearInfo[index].unLock 
            and tonumber(QuickEquipmentController_v2020.getInstance().m_magicWearInfo[index ].unLock) == 0 
            then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("681363"))
            return
        end

        self.m_selectedSkillId = tbl.MagicWearCellSkillId
        self:refreshContent(tbl.MagicWearCellSkillId)
        for k,v in pairs(self.m_selectedSkillTbl or {}) do
            if tbl.MagicWearCellSkillType == v.type and self.m_selectedSkillId == v.skillBaseId then
                if v.selected == true then
                    self.select_index = k
                end
            else
                v.selected = false
            end
        end
        self.ui.tbl_skill:reloadData()
        
        local offset = self.ui.tbl_skill:getContentOffset()
        local viewHeight = self.ui.tbl_skill:getViewSize().height
        local oldWidth, oldHeight = self:oldCellSizeForSkillTable(self.ui.tbl_skill, self.select_index - 1)
        local curWidth, curHeight = self:cellSizeForSkillTable(self.ui.tbl_skill, self.select_index - 1)
        local totalHeight = 106 * (#self.m_selectedSkillTbl - self.select_index)
        local deltaY = curHeight - (viewHeight - (totalHeight + offset.y) - oldHeight) - oldHeight
        offset.y = offset.y - deltaY
        local minOffset = self.ui.tbl_skill:minContainerOffset().y
        local maxOffset = self.ui.tbl_skill:maxContainerOffset().y
        if offset.y < minOffset then
            offset.y = minOffset
        end
        if minOffset <= maxOffset and offset.y > maxOffset then
            offset.y = maxOffset
        end
        self.ui.tbl_skill:setContentOffset(offset)
        
        if tbl.MagicButtonClicked and tonumber(tbl.MagicButtonClicked) == 1 then
            -- 佩戴请求
            if self:checkAvailableWearIndex(tbl.MagicWearCellSkillType) then
                -- MagicManager.wearSkill(tbl.MagicWearCellSkillId, self.m_selectedIconIndex)
                QuickEquipmentController_v2020.getInstance().m_magicWearInfo[tonumber(self.m_selectedIconIndex)].magicId = tbl.MagicWearCellSkillId
                CCSafeNotificationCenter:postNotification("QuickEquip_V2020.magic.skill.refresh")
            else
                -- 176598=同一系列魔法只能佩戴一个！
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("176598"))
            end
        elseif tbl.MagicButtonClicked and tonumber(tbl.MagicButtonClicked) == 2 then 
            -- 卸下请求
            -- MagicManager.takeOffSkill(tbl.MagicWearCellSkillId)
            QuickEquipmentController_v2020.getInstance().m_magicWearInfo[tonumber(self.m_selectedIconIndex)].magicId = ""
            CCSafeNotificationCenter:postNotification("QuickEquip_V2020.magic.skill.refresh")
        end

        self.saveBtn:setEnabled(self:checkChanged())
    end
end

function QuickEquipmentDetailMagicView_v2020:checkAvailableWearIndex( MagicWearCellSkillType )
    --查找 同系技能>当前选择
    for i,v in ipairs(self.m_allWearTbl) do
        if v.type and tonumber(v.type) == tonumber(MagicWearCellSkillType) and i ~= self.m_selectedIconIndex then
            return false
        end
    end
    return true
end

function QuickEquipmentDetailMagicView_v2020:onEnter()
    registerScriptObserver(self, self.titleClickedCB, "QuickEquip_V2020.magic.wear.titleClicked")
    registerScriptObserver(self, self.titleClickedCB, "QuickEquip_V2020.magic.wear.iconClicked")
    registerScriptObserver(self, self.titleClickedCB, "QuickEquip_V2020.magic.wear.skillClicked")
    registerScriptObserver(self, self.refreshInfo,    "QuickEquip_V2020.magic.skill.refresh")
end

function QuickEquipmentDetailMagicView_v2020:onExit()
    unregisterScriptObserver(self, "QuickEquip_V2020.magic.wear.titleClicked")
    unregisterScriptObserver(self, "QuickEquip_V2020.magic.wear.iconClicked")
    unregisterScriptObserver(self, "QuickEquip_V2020.magic.wear.skillClicked")
    unregisterScriptObserver(self, "QuickEquip_V2020.magic.skill.refresh")
end

function QuickEquipmentDetailMagicView_v2020:onInfoButtonClick(  )
    -- MagicManager.updateWearByPos(2)
    local tbl = {}
    tbl["content"] = getLang("176476")
    local view = Drequire("game.CommonPopup.CommonPopView"):create(tbl)
    PopupViewController:addPopupView(view)
end

function QuickEquipmentDetailMagicView_v2020:onTipsButtonClick(  )
    local tbl = {}
    tbl["content"] = getLang("176670")
    local view = Drequire("game.CommonPopup.CommonPopView"):create(tbl)
    PopupViewController:addPopupView(view)
end

function QuickEquipmentDetailMagicView_v2020:onUnlockBtnClick(  )
    if QuickEquipmentController_v2020.getInstance().m_magicWearInfo[tonumber(self.m_selectedIconIndex)] and QuickEquipmentController_v2020.getInstance().m_magicWearInfo[tonumber(self.m_selectedIconIndex)].unLock and tonumber(QuickEquipmentController_v2020.getInstance().m_magicWearInfo[tonumber(self.m_selectedIconIndex) ].unLock) == 0 then -- 解锁槽位
        MagicManager.unLockWearByPos(self.m_selectedIconIndex)
    elseif MagicManager.m_MagicPosColorInfo[tonumber(self.m_selectedIconIndex)] < 5 then --升级槽位
        self:showUpdateEffect()
    end
end

function QuickEquipmentDetailMagicView_v2020:showUpdateEffect()
    self.ui.updateEffectNode:removeAllChildren()
    
    local sx, sy = self.ui.m_unlockNode1:getPosition()
    local dx, dy = self.ui.m_unlockNode2:getPosition()
    local parent = self.ui.m_unlockNode1:getParent()
    
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/skinparticle/"
    local flyTail = ParticleController:call("createParticleForLua", rootPath .. "lockout_expF_3")
    flyTail:setPosition(sx, sy)
    parent:addChild(flyTail)

    local moveto = cc.MoveTo:create(0.4, ccp(dx, dy))
    local function callback() 
        local format = rootPath .. "lockoutExtraction_%d.plist"
        for index = 0, 3 do
            local particle = ParticleController:call("createParticleForLua", string.format(format, index))
            self.ui.updateEffectNode:addChild(particle)
        end
        MagicManager.updateWearByPos(self.m_selectedIconIndex)
        flyTail:removeFromParent()
    end
    local func = cc.CallFunc:create(callback)
    local seq = cc.Sequence:create(moveto, func)
    flyTail:runAction(seq)
end

function QuickEquipmentDetailMagicView_v2020:removeWaitInterface( )
    if self.m_waitInterface then
        self.m_waitInterface:call("remove")
        self.m_waitInterface = nil
    end
end

function QuickEquipmentDetailMagicView_v2020:addWaitInterface( )
    local touchSize = self.ui.node_waitInterface:getContentSize()
    self.m_waitInterface = GameController:call("getInstance"):call("showWaitInterface1", self.ui.node_waitInterface)
    self.m_waitInterface:setPosition(ccp(touchSize.width / 2, touchSize.height / 2))
end

function QuickEquipmentDetailMagicView_v2020:onClickInformation(  )
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(self.m_unlockItemId))
end

return QuickEquipmentDetailMagicView_v2020
