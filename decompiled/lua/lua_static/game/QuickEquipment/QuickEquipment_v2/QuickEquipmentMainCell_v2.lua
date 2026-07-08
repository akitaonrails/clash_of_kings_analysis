local QuickEquipmentMainCell_v2 = class("QuickEquipmentMainCell_v2",
    function()
        return cc.Layer:create()
    end
)

local EquipCellColonmState = {
    Nomal = 0,       -- 正常
    CanBuy = 1,       -- 等级达到，可以购买
    VipUnlock = 2,       -- 等级未达到，跳转
}

local touchDelta = 100  -- 点触生效距离

function QuickEquipmentMainCell_v2:create(idx)
    MyPrint("QuickEquipmentMainCell_v2:create ~~~~~~~~~~~~~~~~~")
    local ret = QuickEquipmentMainCell_v2.new()
    Drequire("game.QuickEquipment.QuickEquipment_v2.QuickEquipmentMainCell_v2_ui"):create(ret)
    ret:initCell()
    return ret
end

function QuickEquipmentMainCell_v2:initCell()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.touchType = 0

    if CCLoadSprite:call("loadDynamicResourceByName", "newHero") then
        CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")
    end

    -- 阵法开，多一条配置
    self.m_maxConfigNum = 9
    if CCCommonUtilsForLua:isFunOpenByKey("new_onekey_change_array_on") and CCCommonUtilsForLua:isFunOpenByKey("aormation") then
        self.m_maxConfigNum = 10
    end

    -- 领主信息
    local lordLv = "Lv "..GlobalData:call("shared"):getProperty("playerInfo"):getProperty("level")    -- 领主等级
    self.ui.m_generalLv:setString(lordLv)
    local lordName = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("name")  -- 领主名称
    self.ui.m_generalName:setString(lordName)
    local lordPic = CCLoadSprite:createSprite(GlobalData:call("shared"):getProperty("playerInfo"):call("getBodyPic"))    -- 领主头像
    -- dump(GlobalData:call("shared"):getProperty("playerInfo"):call("getBodyPic"), " lordPic is: ")
    if lordPic then
        local lordPicSize = 120
        self.ui.m_lordPicNode:removeAllChildren()
        self.ui.m_lordPicNode:addChild(lordPic)
        lordPic:setScale(lordPicSize/lordPic:getContentSize().width)
        lordPic:setAnchorPoint(cc.p(0.5, 0))
    end
end

function QuickEquipmentMainCell_v2:refreshCell(info, idx)
    -- dump(info, "cell info is ~~~~~~~~~~~~")
    self.cellInfo = info
    self.idx = idx + 1

    if table_is_empty(info) then
        local vipPoints = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("vipPoints")
        local vipLevel = VipUtil:call("getVipLevel", vipPoints) + GlobalData:call("shared"):getProperty("playerInfo"):getProperty("SVIPLevel")
        if QuickEquipmentController.getInstance().v_groupData[self.idx] and QuickEquipmentController.getInstance().v_groupData[self.idx].vipLv and tonumber(QuickEquipmentController.getInstance().v_groupData[self.idx].vipLv) <= vipLevel then
            self.cellState = EquipCellColonmState.CanBuy
        else
            self.cellState = EquipCellColonmState.VipUnlock
        end
    else
        self.cellState = EquipCellColonmState.Nomal
    end

    if self.cellState ~= EquipCellColonmState.Nomal then
        self.ui.m_lockedNode:setVisible(true)
        self.ui.m_unlockedNode:setVisible(false)
        -- 设置未解锁栏位的背景图
        local _picIndex = idx % 3
        if _picIndex==0 then
            _picIndex = 3
        end
        local pngName = "quickEquipSetting_".._picIndex..".png"
        local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pngName)
        if (ret) then
            self.ui.m_lockedBg:setSpriteFrame(CCLoadSprite:call("loadResource", pngName))
            CCCommonUtilsForLua:setSpriteGray(self.ui.m_lockedBg, true)
        end  
        self.ui.m_labelActive:setString(getLang("173142"))   -- 173142=激活

        if self.cellState == EquipCellColonmState.CanBuy then   --等级达到，可以解锁，显示价格
            self.ui.m_vipLockNode:setVisible(false)
            self.ui.spr_labelBuyCol:setVisible(true)
            self.ui.m_labelBuyCol1:setVisible(false)
            self.ui.m_labelBuyCol2:setVisible(true)
            if QuickEquipmentController.getInstance().v_groupPrice[self.idx] then 
                self.ui.m_labelBuyCol2:setString(QuickEquipmentController.getInstance().v_groupPrice[self.idx])
            end
        elseif self.cellState == EquipCellColonmState.VipUnlock then    --等级不够，跳转vip界面
            self.ui.m_vipLockNode:setVisible(true)
            self.ui.spr_labelBuyCol:setVisible(false)
            self.ui.m_labelBuyCol1:setVisible(true)
            self.ui.m_labelBuyCol2:setVisible(false)
            if tonumber(QuickEquipmentController.getInstance().v_groupData[self.idx].vipLv) <= 10 then
                -- 173143  VIP等级
                self.ui.m_labelBuyCol1:setString(getLang("173143", QuickEquipmentController.getInstance().v_groupData[self.idx].vipLv)) 
            else
                -- 173144  SVIP等级
                self.ui.m_labelBuyCol1:setString(getLang("173144", tonumber(QuickEquipmentController.getInstance().v_groupData[self.idx].vipLv) - 10)) 
            end
            self.ui.m_vipLockNode:setVisible(true)
            self.ui.m_unlockTip:setString(getLang('173107',tostring(QuickEquipmentController.getInstance():getGroupData(self.idx).vipLv)))    --173107=VIP等级达到{0}级后解锁
        end 
    else   -- 栏位解锁后
        self.ui.m_vipLockNode:setVisible(false)
        self.ui.m_lockedNode:setVisible(false)
        self.ui.m_unlockedNode:setVisible(true)
        self.ui.m_nameTTF:setString(info.cellName)
        self.ui.m_renameSpr:setPositionX(self.ui.m_nameTTF:getPositionX()+self.ui.m_nameTTF:getContentSize().width/2+self.ui.m_renameSpr:getContentSize().width/2+10)
        self:refreshUseState()
        self:refreshItemShow()
    end
end

-- 刷新配置提示,是否正在使用还是未配置
function QuickEquipmentMainCell_v2:refreshUseState()
    local unconfig = self:getUnconfigedItemCnt()
    -- 正在使用的配置索引
    local lastUse = cc.UserDefault:getInstance():getIntegerForKey("QuickEquipmentMainCell_LastUseIndex" .. utils.getSelfUid(), 0)
    if self.idx == lastUse then
        self.ui.m_activeLabel:setString(getLang("550077"))    -- 550077=激活中
        self.ui.m_activeLabel:setColor(cc.c3b(132, 233, 170))
        self.ui.m_switchBtn:setEnabled(true)
    elseif unconfig ~= self.m_maxConfigNum then
        self.ui.m_activeLabel:setString(getLang("550069"))    -- 550069=空闲
        self.ui.m_activeLabel:setColor(cc.c3b(255, 255, 255))
        self.ui.m_switchBtn:setEnabled(true)
    elseif unconfig == self.m_maxConfigNum then
        self.ui.m_activeLabel:setString(getLang("550070"))  -- 550070=未配置
        self.ui.m_activeLabel:setColor(cc.c3b(255, 35, 35))
        self.ui.m_switchBtn:setEnabled(false)
    end
end

-- 刷新配置栏位名称
function QuickEquipmentMainCell_v2:refreshCellName(index)
    if tolua.cast(index,"CCInteger"):getValue() == self.idx then
        local groupData = QuickEquipmentController.getInstance():getGroupData(self.idx)
        self.cellInfo.cellName = groupData.title
        self.ui.m_nameTTF:setString(self.cellInfo.cellName)
    end
end

-- 获取未配置的装备、龙等等条目的数量
function QuickEquipmentMainCell_v2:getUnconfigedItemCnt()
    local count = 0
    if self.cellInfo.lordData then
        local itemCnt = 0
        for _,v in pairs(self:getEquipList()) do
            itemCnt = itemCnt + 1
        end    
        count = count + (7 - itemCnt)
        if self.cellInfo.lordData.knight == nil or self.cellInfo.lordData.knight == "" then
            count = count + 1
        end
        if self.cellInfo.lordData.dragonConfigId == nil or self.cellInfo.lordData.dragonConfigId == "" or self.cellInfo.lordData.dragonConfigId == "0" then
            count = count + 1
        end
        if CCCommonUtilsForLua:isFunOpenByKey("new_onekey_change_array_on") then
            if self.cellInfo.lordData.aormationId == nil or self.cellInfo.lordData.aormationId == "" or self.cellInfo.lordData.aormationId == "0" then
                count = count + 1
            end
        end
    else
        return self.m_maxConfigNum
    end
    return count
end

-- 获取已配置的装备列表
-- 前六个是装备，第七个是龙晶
function QuickEquipmentMainCell_v2:getEquipList()
    local equipList = {}
    if self.cellInfo.lordData then
        QuickEquipmentController.getInstance():setCurIndex(self.idx)
        local allEquipList = QuickEquipmentController.getInstance():getEquipData()
        -- dump(allEquipList,'QuickEquipmentMainCell_v2:getEquipList allEquipList')
        for i = 1, 7 do
            for key, equipData in pairs(allEquipList[i] or {}) do
                if equipData and equipData.m_on and self.cellInfo.lordData.id == equipData.m_heroId then
                    equipList[i] = equipData.equipData
                    break
                end
            end
        end
    end
    return equipList
end

-- 刷新装备、龙晶、驻守龙等条目的展示
function QuickEquipmentMainCell_v2:refreshItemShow()
    if self.cellInfo.lordData == nil then
        for i = 1, 6 do
            local m_equipNode = self.ui["m_itemNode"..i]      -- 装备node
            m_equipNode:removeAllChildren()
        end
        self.ui.m_graphemeTTF:setString(getLang("550070"))  -- 550070=未配置
        self.ui.m_glassTTF:setString(getLang("550070"))
        self.ui.m_dragonTTF:setString(getLang("550070"))
        self.ui.m_arrayTTF:setString(getLang("550070")) 
        if self.m_maxConfigNum and self.m_maxConfigNum > 0 then
            self.ui.m_pointNode:setVisible(true)
            self.ui.m_numTTF:setString(tostring(self.m_maxConfigNum))
        else
            self.ui.m_pointNode:setVisible(false)
        end
        return
    end

    local equipList = self:getEquipList() 
    -- 装备显示
    for i = 1, 6 do
        local m_equipNode = self.ui["m_itemNode"..i]      -- 装备node
        m_equipNode:removeAllChildren()

        local equipInfo = equipList[i]
        if equipInfo then   -- 有装备
            --【Awen】lua装备图标
            if CCCommonUtilsForLua:isFunOpenByKey("lua_equip_icon") then
                Drequire("game.equipment.EquipmentIcon"):createByNodeAndData(m_equipNode, {eUuid=equipInfo:call("getUuid"), size=70})
            else
                local equipId = equipInfo:call("getEquipId")
                -- Dprint('QuickEquipmentMainCell_v2:refreshItemShow equipId',equipId)
                local quality = equipInfo:call("getColor")
                local bgPic = CCCommonUtilsForLua:call("getToolBgByColor", quality)
                local bgSpr = CCLoadSprite:call("createSprite", bgPic)
                CCCommonUtilsForLua:call("setSpriteMaxSize", bgSpr, 70, true)
                m_equipNode:addChild(bgSpr)
        
                local pic = CCCommonUtilsForLua:call("getIcon", tostring(equipId))
                local spr = CCLoadSprite:call("createSprite", pic, 4)
                CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 70, true)
                m_equipNode:addChild(spr)    

                if CCCommonUtilsForLua:isFunOpenByKey("equipment_strengthen") and equipInfo:call("getCanStrength") then
                    local _strengthLv = atoi(equipInfo:call("getStrengthLevel"))
                    if _strengthLv > 0 then
                        local _sprName = "equipment_strength_" .. _strengthLv .. ".png"
                        local _sprFrame = CCLoadSprite:call("getSF", _sprName)
                        if _sprFrame then
                            local _sprIcon = CCLoadSprite:createSprite(_sprName)
                            _sprIcon:setPosition(cc.p(25, 30))
                            m_equipNode:addChild(_sprIcon)
                        end
                    end
                end
            end
        end
    end
    -- 龙晶显示
    local glassInfo = equipList[7]
    if glassInfo then
        local glassName = glassInfo:call("getName")
        self.ui.m_glassTTF:setString(getLang(glassName))
        -- self.ui.m_glassTTF:setColor(cc.c3b(255, 255, 255))

        local quality = glassInfo:call("getColor")
        local bgPic = CCCommonUtilsForLua:call("getToolBgByColor", quality)
        local labelColor = CCCommonUtilsForLua:call("getItemColor", quality)
        self.ui.m_glassTTF:setColor(labelColor)

        self.ui.m_glassBgSpr:setSpriteFrame(CCLoadSprite:call("loadResource", bgPic))
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_glassBgSpr, 48, true)

        local equipId = glassInfo:call("getEquipId")
        local picStr = CCCommonUtilsForLua:call("getIcon", CC_ITOA(equipId))
        local spf = CCLoadSprite:call("getSF", picStr)
        if spf then
            self.ui.m_glassSpr:setSpriteFrame(spf)
            CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_glassSpr, 48, true)
        end
    else
        self.ui.m_glassTTF:setString(getLang("550070"))   -- 550070=未配置
        self.ui.m_glassTTF:setColor(cc.c3b(150, 58, 58))
    end
    -- 龙语显示
    local graphemeInfo = KnightTitleController:call("getKnightInfoById", tonumber(self.cellInfo.lordData.knight))
    if graphemeInfo then
        local graphemeName = graphemeInfo:call("getName")
        self.ui.m_graphemeTTF:setString(getLang(graphemeName))
        self.ui.m_graphemeTTF:setColor(cc.c3b(255, 255, 255))
    else
        self.ui.m_graphemeTTF:setString(getLang("550070"))  -- 550070=未配置
        self.ui.m_graphemeTTF:setColor(cc.c3b(150, 58, 58))
    end
    -- 驻守龙显示
    local dragonInfo = DragonController:call("getDragonInfoByDragonBaseId",self.cellInfo.lordData.dragonConfigId)
    if dragonInfo then
        local dragonName = dragonInfo:call("getName")
        self.ui.m_dragonTTF:setString(getLang(dragonName))
        self.ui.m_dragonTTF:setColor(cc.c3b(255, 255, 255))


    -- local color = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", dragonInfo.baseId, "color"))
    -- local sprBG = DragonColor[color+1]
    -- local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprBG)
    -- if sf then
    --     self.ui.m_colorSprite:setSpriteFrame(sf)
    -- end

        local picName = dragonInfo:call("getHeadPic")

        local spf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName)
        if spf then
            self.ui.m_dragonSpr:setSpriteFrame(spf)
            CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_dragonSpr, 48, true)
        end
    else
        self.ui.m_dragonTTF:setString(getLang("550070"))  -- 550070=未配置
        self.ui.m_dragonTTF:setColor(cc.c3b(150, 58, 58))
    end
    -- 阵法显示
    self.ui.m_nodeArray:setVisible(false)
    local tacticalName = CCCommonUtilsForLua:call("getPropByIdGroup", "Aormation_info", self.cellInfo.lordData.aormationId, "name")
    if CCCommonUtilsForLua:isFunOpenByKey("new_onekey_change_array_on") then
        self.ui.m_nodeArray:setVisible(true)
        if tacticalName == "" or tacticalName == nil then
            self.ui.m_arrayTTF:setString(getLang("550070"))   -- 550070=未配置
        else
            self.ui.m_arrayTTF:setString(getLang(tacticalName))
        end    
    end
    -- 红点标记显示未配置数目
    local unconfigNum = self:getUnconfigedItemCnt()
    -- self.ui.m_numTTF:setString(tostring(unconfigNum))

    if unconfigNum and unconfigNum > 0 then
        self.ui.m_pointNode:setVisible(true)
        self.ui.m_numTTF:setString(tostring(unconfigNum))
    else
        self.ui.m_pointNode:setVisible(false)
    end

    -- 天赋
    self.ui.m_nodeTalent:setVisible(false)
    
    if CCCommonUtilsForLua:isFunOpenByKey("onekey_talent_v2") then
        self.ui.m_talentBg:setVisible(false)
        self.ui.m_nodeTalent:setVisible(true)
        local general = GlobalData:call("shared"):getProperty("generals")
        local generalInfo = table.firstvalue(general)
        local skillIndex = atoi(self.cellInfo.lordData.skillIndex)
        if generalInfo and skillIndex > 0 then
            self.ui.m_talentName:setString(getLang("660911")..tostring(skillIndex)) -- 660911 技能组
            -- 当前设置的天赋页
            local skillMap = generalInfo:getProperty("generalSkillMaps")
            local talentData = skillMap[skillIndex-1]
            if talentData then
                local talentGroup = {"50000", "50001", "50002"}
                local talentPoints = {0, 0, 0}
                for i,v in ipairs(talentGroup or {}) do
                    for _,vv in pairs(talentData[v] or {}) do
                        talentPoints[i] = talentPoints[i] + vv:getProperty("level")
                    end
                end
    
                local maxGroupPoint = 0
                local maxGroupIndex = 0
                for i,v in ipairs(talentPoints or {}) do
                    if maxGroupPoint < v then
                        maxGroupPoint = v
                        maxGroupIndex = i
                    end
                end
    
                if maxGroupIndex > 0 then
                    self.ui.m_talentBg2:setVisible(true)
                    self.ui.m_talentIcon:setVisible(true)
                    self.ui.m_skillIcon:setVisible(false)
    
                    local groupIcon = "allianceWar.png"
                    if maxGroupIndex == 2 then
                        groupIcon = "tile_pop_icon23.png"
                    elseif maxGroupIndex == 3 then
                        groupIcon = "item003.png"
                    end
                    local groupIconFrame = CCLoadSprite:call("getSF", groupIcon)
                    if groupIconFrame then
                        self.ui.m_talentIcon:setSpriteFrame(groupIconFrame)
                    end
                else
                    self.ui.m_talentBg2:setVisible(false)
                    self.ui.m_talentIcon:setVisible(false)
                    self.ui.m_skillIcon:setVisible(true)
                end
            end
        else
            self.ui.m_talentBg2:setVisible(false)
            self.ui.m_talentIcon:setVisible(false)
            self.ui.m_skillIcon:setVisible(true)
            self.ui.m_talentName:setString(getLang("550070"))  -- 550070=未配置
        end
    elseif CCCommonUtilsForLua:isFunOpenByKey("onekey_talent") then
        local talentData = QuickEquipmentController.getInstance():getCloneSettingSkillData(SettingListPlayerId, true)
        if talentData then
            self.ui.m_nodeTalent:setVisible(true)
            local talentGroup = {"50000", "50001", "50002"}
            local talentPoints = {0, 0, 0}
            for i,v in ipairs(talentGroup or {}) do
                for _,vv in pairs(talentData[v] or {}) do
                    talentPoints[i] = talentPoints[i] + atoi(vv)
                end
            end

            local maxGroupPoint = 0
            local maxGroupIndex = 0
            for i,v in ipairs(talentPoints or {}) do
                if maxGroupPoint < v then
                    maxGroupPoint = v
                    maxGroupIndex = i
                end
            end

            if maxGroupIndex > 0 then
                self.ui.m_talentBg2:setVisible(true)
                self.ui.m_talentIcon:setVisible(true)
                CCCommonUtilsForLua:setSpriteGray(self.ui.m_talentBg, false)

                local groupIcon = "allianceWar.png"
                if maxGroupIndex == 2 then
                    groupIcon = "tile_pop_icon23.png"
                elseif maxGroupIndex == 3 then
                    groupIcon = "item003.png"
                end
                local groupIconFrame = CCLoadSprite:call("getSF", groupIcon)
                if groupIconFrame then
                    self.ui.m_talentIcon:setSpriteFrame(groupIconFrame)
                end
            else
                self.ui.m_talentBg2:setVisible(false)
                self.ui.m_talentIcon:setVisible(false)
                CCCommonUtilsForLua:setSpriteGray(self.ui.m_talentBg, true)
            end
        end
    end
end

-- 配置栏位如果在激活状态下去更改配置，即在配置页内保存后，需要取消栏位的激活状态
-- function QuickEquipmentMainCell_v2:saveRefreshState()
--     cc.UserDefault:getInstance():setIntegerForKey("QuickEquipmentMainCell_LastUseIndex", 0)
--     cc.UserDefault:getInstance():flush()
--     self:refreshUseState()
-- end

function QuickEquipmentMainCell_v2:onEnter()
    -- registerScriptObserver(self, self.saveRefreshState, "QuickEquipment_saveData")
    registerScriptObserver(self, self.refreshCellName, 'QucikEquipmentCell:refresh')
    registerScriptObserver(self, self.refreshUseState, 'QuickEquipmentMainCell_LastUseIndex')
end

function QuickEquipmentMainCell_v2:onExit()
    -- unregisterScriptObserver(self, 'QuickEquipment_saveData')
    unregisterScriptObserver(self, 'QucikEquipmentCell:refresh')
    unregisterScriptObserver(self, 'QuickEquipmentMainCell_LastUseIndex')
end

function QuickEquipmentMainCell_v2:onTouchBegan(x, y)
    self.startTouchPt = cc.p(x, y)    
    if isTouchInside(self.ui.m_renameSpr, x, y) then
        self.touchType = 1
        return true
    elseif self.ui.m_vipLockNode:isVisible() and isTouchInside(self.ui.m_vipLockNode, x, y) then
        self.touchType = 2
        return true
    end
    return false
end

function QuickEquipmentMainCell_v2:onTouchMoved(x, y)
    if self.touchType ~= 0 and ccpSquareDistance(self.startTouchPt, cc.p(x, y)) > touchDelta then
        self.touchType = 0
    end    
end

function QuickEquipmentMainCell_v2:onTouchEnded(x, y)
    if isTouchInside(self.ui.m_renameSpr, x, y) and self.touchType == 1 then
        local view = Drequire("game.QuickEquipment.QuickEquipmentRename"):create(self.idx)
        PopupViewController:addPopupView(view) 
    elseif isTouchInside(self.ui.m_vipLockNode, x, y) and self.touchType == 2 then
        local function confirm()
            local vipView = Drequire("game.Vip.VipDetailView"):create()
            PopupViewController:addPopupInView(vipView)
        end
        --173108=您的VIP等级过低，无法开启该分组\n点击按钮立即前往提高VIP等级！
        local view = YesNoDialog:show(getLang("173108"), confirm)
        YesNoDialog:showCancelButton(view)
    end
    self.touchType = 0   
end

-- 配置
function QuickEquipmentMainCell_v2:onClickConfig()
    QuickEquipmentController.getInstance():setCurIndex(self.idx)
    local lordInfo = {type = 0}
    if self.cellInfo.lordData then
        lordInfo = self.cellInfo.lordData
    end
    local view = Drequire("game.QuickEquipment.QuickEquipmentDetailView"):create(lordInfo)
    PopupViewController:addPopupInView(view)
end

-- 切换 
function QuickEquipmentMainCell_v2:onClickSwitch()
    if self.cellState == EquipCellColonmState.Nomal and QuickEquipmentController.getInstance():isCanChange(self.idx) then
        local dragonId = self.cellInfo.lordData.dragonConfigId ~= "0" and self.cellInfo.lordData.dragonConfigId or nil
        local dragonInMarch = false
        local dragonInfo = DragonController:call("getDragonInfoByDragonBaseId", dragonId)
        -- 若有龙正在出征时
        if dragonInfo then
            dragonInMarch = dragonInfo:call("getInMarch")
            if dragonInMarch then dragonId = nil end
        end

        local arrayId = self.cellInfo.lordData.aormationId ~= "0" and self.cellInfo.lordData.aormationId or nil
        local arrayInMarch = false
        if arrayId then
            local arrayState = TacticalDepController.getInstance().TacticalActData[tostring(arrayId)].state
            if arrayState == 2 then    -- 出征队伍正在使用阵法
                arrayInMarch = true
                arrayId = nil
            end
        end

        if dragonInMarch or arrayInMarch then
            local function confirmFunc()
                local function externFunc()
                    if not dragonInMarch and dragonInfo then
                        DragonController:call("changeActiveDragon", dragonInfo:call("getUuid"))
                    end
    
                    cc.UserDefault:getInstance():setIntegerForKey("QuickEquipmentMainCell_LastUseIndex" .. utils.getSelfUid(), self.idx)
                    cc.UserDefault:getInstance():flush()
                    CCSafeNotificationCenter:postNotification("QuickEquipmentMainCell_LastUseIndex",CCInteger:create(self.idx))        
                end
                -- QuickEquipmentController.getInstance():startReloadInfo(self.idx, dragonId, arrayId)
                -- 该部分协议和changeActiveDragon切换驻守龙的方法同时使用会有显示bug，目前龙和阵法的字段暂时都不传，切换守城的龙和阵法完全由前端走别的控制方法
                QuickEquipmentController.getInstance():startReloadInfo(self.idx, nil, nil, externFunc)

            end

            local function noFunc()
                PopupViewController:call("removeLastPopupView")
            end    
            
            local view = YesNoDialog:show(getLang(""), confirmFunc, 0, false, noFunc)
            YesNoDialog:showCancelButton(view)       
        else

            local function externFunc()
                if dragonInfo then
                    DragonController:call("changeActiveDragon", dragonInfo:call("getUuid"))
                end
                cc.UserDefault:getInstance():setIntegerForKey("QuickEquipmentMainCell_LastUseIndex" .. utils.getSelfUid(), self.idx)
                cc.UserDefault:getInstance():flush()
                CCSafeNotificationCenter:postNotification("QuickEquipmentMainCell_LastUseIndex",CCInteger:create(self.idx))
            end
            -- QuickEquipmentController.getInstance():startReloadInfo(self.idx, dragonId, arrayId)
            QuickEquipmentController.getInstance():startReloadInfo(self.idx, nil, nil, externFunc)  -- 后两个字段暂时为空，原因同上
        end
    else
        LuaController:flyHint("", "", getLang("550070"))    -- 550070=未配置
    end
end

-- 购买栏位
function QuickEquipmentMainCell_v2:onClickBuyCol()
    if self.cellState == EquipCellColonmState.CanBuy then
        -- 可以购买
        local function confirmFunc()
            QuickEquipmentController.getInstance():buyColumn()
        end
        local dialog = YesNoDialog:call("show", getLang("9500091", QuickEquipmentController.getInstance().v_groupPrice[self.idx], self.idx), cc.CallFunc:create(confirmFunc)) --9500091=是否确认花费{0}金币解锁一键切换第{1}个栏位？
    elseif self.cellState == EquipCellColonmState.VipUnlock then
        --打开VIP
        local vipView = Drequire("game.Vip.VipDetailView"):create()
        PopupViewController:addPopupInView(vipView)
    end
end

return QuickEquipmentMainCell_v2
