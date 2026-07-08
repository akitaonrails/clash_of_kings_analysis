--[[
    QuickEquipmentMainCell_v2020
    一键换装 - 配置列表界面 Cell
]]

local QuickEquipmentMainCell_v2020 = class("QuickEquipmentMainCell_v2020",
    function()
        return cc.Layer:create()
    end
)

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

local EquipCellColonmState = {
    Nomal = 0,     -- 正常
    CanBuy = 1,    -- 等级达到，可以购买
    VipUnlock = 2, -- 等级未达到，跳转
}

local touchDelta = 100  -- 点触生效距离

function QuickEquipmentMainCell_v2020:create(idx)
    local ret = QuickEquipmentMainCell_v2020.new()
    Drequire("game.QuickEquipment_v2020.QuickEquipmentMainCell_v2020_ui"):create(ret)
    ret:initCell()
    return ret
end

function QuickEquipmentMainCell_v2020:initCell()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.touchType = 0

    if CCLoadSprite:call("loadDynamicResourceByName", "newHero") then
        CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")
    end

    CCLoadSprite:call("loadDynamicResourceByName", "FormationTrain_face")
    CCLoadSprite:call("loadDynamicResourceByName", "magic_face")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_03")
    CCLoadSprite:call("loadDynamicResourceByName", "BattleBook_face")
    self.m_maxConfigNum = 14
    if not isFunOpenByKey('formation_train_close_1') then  -- 阵法开，多一条配置
        self.m_maxConfigNum = 15
    end

    -- 领主信息
    local lordLv = "Lv "..GlobalData:call("shared"):getProperty("playerInfo"):getProperty("level")    -- 领主等级
    self.ui.m_generalLv:setString(lordLv)
    local lordName = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("name")  -- 领主名称
    self.ui.m_generalName:setString(lordName)
    local lordPic = CCLoadSprite:createSprite(GlobalData:call("shared"):getProperty("playerInfo"):call("getBodyPic"))    -- 领主头像
    if lordPic then
        local lordPicSize = 120
        self.ui.m_lordPicNode:removeAllChildren()
        self.ui.m_lordPicNode:addChild(lordPic)
        lordPic:setScale(lordPicSize/lordPic:getContentSize().width)
        lordPic:setAnchorPoint(cc.p(0.5, 0))
    end

    self.m_magicBgSpr = {
        self.ui.m_magic1BgSpr,
        self.ui.m_magic2BgSpr
    }
    self.m_magicSpr = {
        self.ui.m_magic1Spr,
        self.ui.m_magic2Spr
    }
    self.m_magicLabel = {
        self.ui.m_magic1Label,
        self.ui.m_magic2Label
    }
end

function QuickEquipmentMainCell_v2020:refreshCell(info, idx)
    self.cellInfo = info
    self.idx = idx + 1

    if table_is_empty(info) then
        local vipPoints = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("vipPoints")
        local vipLevel = VipUtil:call("getVipLevel", vipPoints) + GlobalData:call("shared"):getProperty("playerInfo"):getProperty("SVIPLevel")
        local groupData = QuickEquipmentController_v2020.getInstance().v_groupData[self.idx]
        if groupData and groupData.vipLv and tonumber(groupData.vipLv) <= vipLevel then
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
            local groupPrice = QuickEquipmentController_v2020.getInstance().v_groupPrice
            if groupPrice[self.idx] then 
                self.ui.m_labelBuyCol2:setString(groupPrice[self.idx])
                local fix = CCCommonUtilsForLua:call("getEffectValueByNum", 6251)
                if  fix > 0 then
                    local baseValue = groupPrice[self.idx]
                    local checkValue = math.max(0, baseValue * (1 - fix/100))
                    checkValue = math.floor(checkValue)
                    self.ui.m_labelBuyCol2:setString(checkValue)
                end
            end

            local settingList = QuickEquipmentController_v2020.getInstance():getSettingList(self.idx-1)
            self.ui.m_unlockBtn:setEnabled(settingList ~= nil)
        elseif self.cellState == EquipCellColonmState.VipUnlock then    --等级不够，跳转vip界面
            self.ui.m_vipLockNode:setVisible(true)
            self.ui.spr_labelBuyCol:setVisible(false)
            self.ui.m_labelBuyCol1:setVisible(true)
            self.ui.m_labelBuyCol2:setVisible(false)
            if tonumber(QuickEquipmentController_v2020.getInstance().v_groupData[self.idx].vipLv) <= 10 then
                -- 173143  VIP等级
                self.ui.m_labelBuyCol1:setString(getLang("173143", QuickEquipmentController_v2020.getInstance().v_groupData[self.idx].vipLv)) 
            else
                -- 173144  SVIP等级
                self.ui.m_labelBuyCol1:setString(getLang("173144", tonumber(QuickEquipmentController_v2020.getInstance().v_groupData[self.idx].vipLv) - 10)) 
            end
            self.ui.m_vipLockNode:setVisible(true)
            self.ui.m_unlockTip:setString(getLang('173107',tostring(QuickEquipmentController_v2020.getInstance():getGroupData(self.idx).vipLv)))    --173107=VIP等级达到{0}级后解锁
        end 
    else   -- 栏位解锁后
        self.ui.m_vipLockNode:setVisible(false)
        self.ui.m_lockedNode:setVisible(false)
        self.ui.m_unlockedNode:setVisible(true)
        self.ui.m_nameTTF:setString(info.cellName)
        local renameWidth = self.ui.m_renameSpr:getContentSize().width
        local renamePos = self.ui.m_nameTTF:getPositionX() + self.ui.m_nameTTF:getContentSize().width + renameWidth/2 + 10
        self.ui.m_renameSpr:setPositionX(renamePos)
        self.ui.m_pointNode:setPositionX(renamePos + 40)
        self.ui.m_lableGroup:setString(info.settingConfig.index)
        self.m_equipList = self:getEquipList() 
        self:refreshUseState()
        self:refreshItemShow()
    end
end

-- 刷新配置提示,是否正在使用还是未配置
function QuickEquipmentMainCell_v2020:refreshUseState()
    local unconfig = self:getUnconfigedItemCnt()
    -- 正在使用的配置索引
    local lastUse = cc.UserDefault:getInstance():getIntegerForKey("QuickEquipmentMainCell_LastUseIndex" .. utils.getSelfUid(), 0)
    self.ui.m_sprSelect:setVisible(self.idx == lastUse)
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
function QuickEquipmentMainCell_v2020:refreshCellName(obj)
    if obj:getValue() == self.idx then
        local groupData = QuickEquipmentController_v2020.getInstance():getGroupData(self.idx)
        self.cellInfo.cellName = groupData.title
        self.ui.m_nameTTF:setString(self.cellInfo.cellName)
        local renameWidth = self.ui.m_renameSpr:getContentSize().width
        local renamePos = self.ui.m_nameTTF:getPositionX() + self.ui.m_nameTTF:getContentSize().width + renameWidth/2 + 10
        self.ui.m_renameSpr:setPositionX(renamePos)
        self.ui.m_pointNode:setPositionX(renamePos + 40)
    end
end

-- 获取未配置的装备、龙等等条目的数量
function QuickEquipmentMainCell_v2020:getUnconfigedItemCnt()
    local count = 0
    local settingConfig = self.cellInfo.settingConfig
    if settingConfig then
        local itemCnt = 0
        for _,v in pairs(self.m_equipList) do
            itemCnt = itemCnt + 1
        end    
        count = count + (7 - itemCnt)

        if settingConfig.knightTitle == nil or settingConfig.knightTitle == "" then
            count = count + 1
        end

        if settingConfig.dragonUuid == nil or settingConfig.dragonUuid == "" or settingConfig.dragonUuid == "0" then
            count = count + 1
        end
        
        if atoi(settingConfig.lordTalent) <= 0 then
            count = count + 1
        end

        if not isFunOpenByKey('formation_train_close_1') and atoi(settingConfig.formationPage) <= 0 then
            count = count + 1
        end
        
        -- if not settingConfig.tacticsUid or settingConfig.tacticsUid == "" then
        --     count = count + 1
        -- end

        local tempCount = 0
        if settingConfig.magicSkills then
            for index, value in ipairs(settingConfig.magicSkills) do
                if value and value ~= "" and value ~= "-1" then
                    tempCount = tempCount + 1
                end
            end
        end
        count = count + 2 - tempCount

        if atoi(settingConfig.wunder) <= 0 then
            count = count + 1
        end

        if atoi(settingConfig.crownId) <= 0 then
            count = count + 1
        end
    else
        return self.m_maxConfigNum
    end
    return count
end

-- 获取已配置的装备列表
-- 前六个是装备，第七个是龙晶
function QuickEquipmentMainCell_v2020:getEquipList()
    local equipList = {}
    QuickEquipmentController_v2020.getInstance():setCurIndex(self.idx)
    local allEquipList = QuickEquipmentController_v2020.getInstance():getEquipData()
    for i = 1, 7 do
        for key, equipData in pairs(allEquipList[i] or {}) do
            if equipData and equipData.m_on and SettingListPlayerId == equipData.m_heroId then
                equipList[i] = equipData.equipData
                break
            end
        end
    end
    return equipList
end

-- 刷新装备、龙晶、驻守龙等条目的展示
function QuickEquipmentMainCell_v2020:refreshItemShow()

    self.ui.m_dragonTTF:setVisible(not CCCommonUtilsForLua:isFunOpenByKey("double_dragon_garrison"))
    self.ui.m_zhushouTag:setVisible(CCCommonUtilsForLua:isFunOpenByKey("double_dragon_garrison"))
    self.ui.m_shouchengNode:setVisible( CCCommonUtilsForLua:isFunOpenByKey("double_dragon_garrison") )
    if CCCommonUtilsForLua:isFunOpenByKey("double_dragon_garrison") then 
        self.ui.m_garrisondragonTTF:setString(getLang("550070"))
    end

    if self.cellInfo.settingConfig == nil then
        for i = 1, 6 do
            local m_equipNode = self.ui["m_itemNode"..i]      -- 装备node
            m_equipNode:removeAllChildren()
        end
        self.ui.m_graphemeTTF:setString(getLang("550070"))  -- 550070=未配置
        self.ui.m_glassTTF:setString(getLang("550070"))
        self.ui.m_dragonTTF:setString(getLang("550070"))
        -- self.ui.m_arrayTTF:setString(getLang("550070")) 
        if self.m_maxConfigNum and self.m_maxConfigNum > 0 then
            self.ui.m_pointNode:setVisible(true)
            self.ui.m_numTTF:setString(tostring(self.m_maxConfigNum))
        else
            self.ui.m_pointNode:setVisible(false)
        end

        

        return
    end

    -- 装备显示
    for i = 1, 6 do
        local m_equipNode = self.ui["m_itemNode"..i]      -- 装备node
        m_equipNode:removeAllChildren()

        local equipInfo = self.m_equipList[i]
        if equipInfo then   -- 有装备
            --【Awen】lua装备图标
            if CCCommonUtilsForLua:isFunOpenByKey("lua_equip_icon") then
                Drequire("game.equipment.EquipmentIcon"):createByNodeAndData(m_equipNode, {eUuid=equipInfo:call("getUuid"), size=70})
            else
                local equipId = equipInfo:call("getEquipId")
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
    local glassInfo = self.m_equipList[7]
    if glassInfo then
        local glassName = glassInfo:call("getName")
        self.ui.m_glassTTF:setString(getLang(glassName))
        -- self.ui.m_glassTTF:setColor(cc.c3b(255, 255, 255))

        local quality = glassInfo:call("getColor")
        local bgPic = CCCommonUtilsForLua:call("getToolBgByColor", quality)
        local labelColor = CCCommonUtilsForLua:call("getItemColor", quality)
        self.ui.m_glassTTF:setColor(labelColor)

        self.ui.m_glassBgSpr:setVisible(false)
        self.ui.m_glassSpr:setVisible(true)
        self.ui.m_glassBgSpr1:setSpriteFrame(CCLoadSprite:call("loadResource", bgPic))
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_glassBgSpr1, 48, true)

        local equipId = glassInfo:call("getEquipId")
        local picStr = CCCommonUtilsForLua:call("getIcon", CC_ITOA(equipId))
        local spf = CCLoadSprite:call("getSF", picStr)
        if spf then
            self.ui.m_glassSpr:setSpriteFrame(spf)
            CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_glassSpr, 48, true)
        end
    else
        self.ui.m_glassBgSpr:setVisible(true)
        self.ui.m_glassBgSpr1:setVisible(false)
        self.ui.m_glassSpr:setVisible(false)
        self.ui.m_glassBgSpr:setSpriteFrame(CCLoadSprite:call("loadResource", "icon_longJingShop.png"))
        self.ui.m_glassTTF:setString(getLang("550070"))   -- 550070=未配置
        self.ui.m_glassTTF:setColor(cc.c3b(150, 58, 58))
    end

    -- 龙语显示
    local graphemeInfo = KnightTitleController:call("getKnightInfoById", tonumber(self.cellInfo.settingConfig.knightTitle))
    if graphemeInfo then
        local graphemeName = graphemeInfo:call("getName")
        self.ui.m_graphemeTTF:setString(getLang(graphemeName))
        self.ui.m_graphemeTTF:setColor(cc.c3b(255, 255, 255))
    else
        self.ui.m_graphemeTTF:setString(getLang("550070"))  -- 550070=未配置
        self.ui.m_graphemeTTF:setColor(cc.c3b(150, 58, 58))
    end

    -- 驻守龙显示
    dump(self.cellInfo.settingConfig)
    local dragonUuid = self.cellInfo.settingConfig.dragonUuid
    if dragonUuid and dragonUuid ~= "" then
        local dragonInfo = DragonController:call("getDragonInfoByUuid", dragonUuid)
        self.ui.m_dragonBgSpr:setVisible(false)
        self.ui.m_dragonSpr:setVisible(true)
        local dragonName = dragonInfo:call("getName")
        self.ui.m_dragonTTF:setString(getLang(dragonName))
        self.ui.m_dragonTTF:setColor(cc.c3b(255, 255, 255))

        local picName = dragonInfo:call("getHeadPic")
        local spf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName)
        if spf then
            self.ui.m_dragonSpr:setSpriteFrame(spf)
            CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_dragonSpr, 48, true)
        end
    else
        self.ui.m_dragonBgSpr:setVisible(true)
        self.ui.m_dragonSpr:setVisible(false)
        self.ui.m_dragonTTF:setString(getLang("550070"))  -- 550070=未配置
        self.ui.m_dragonTTF:setColor(cc.c3b(150, 58, 58))
    end

    --守城龙显示
    local garrisonDragonUuid = self.cellInfo.settingConfig.garrisonDragonUuid
    if garrisonDragonUuid and garrisonDragonUuid~= "" then 
        local dragonInfo = DragonController:call("getDragonInfoByUuid", garrisonDragonUuid)
        self.ui.m_garrisondragonBgSpr:setVisible(false)
        self.ui.m_garrisondragonSpr:setVisible(true)
        local dragonName = dragonInfo:call("getName")
        self.ui.m_garrisondragonTTF:setString(getLang(dragonName))
        self.ui.m_garrisondragonTTF:setColor(cc.c3b(255, 255, 255))

        local picName = dragonInfo:call("getHeadPic")
        local spf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName)
        if spf then
            self.ui.m_garrisondragonSpr:setSpriteFrame(spf)
            CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_garrisondragonSpr, 48, true)
        end
    else
        self.ui.m_garrisondragonBgSpr:setVisible(true)
        self.ui.m_garrisondragonSpr:setVisible(false)
        self.ui.m_garrisondragonTTF:setString(getLang("550070"))  -- 550070=未配置
        self.ui.m_garrisondragonTTF:setColor(cc.c3b(150, 58, 58))
    end

    -- 阵法显示
    local formationPage = tonumber(self.cellInfo.settingConfig.formationPage)

    local isformationPage = false 
    if formationPage and formationPage > 0 then
        isformationPage  =  true
        local control = require("game.formationTrain.FormationTrainCtr"):getInstance()
        local bagModel = control:getBagModel()
        local name = bagModel:getPageNameByIdx(formationPage)
        self.ui.m_formationLabel:setString(name)
        self.ui.m_formationLabel:setColor(cc.c3b(255, 255, 255))
    else
        self.ui.m_formationLabel:setString(getLang("550070"))  -- 550070=未配置
        self.ui.m_formationLabel:setColor(cc.c3b(150, 58, 58))
    end
    
    --战技书显示
    
    if not  isformationPage then   
        local tacticsUid =   self.cellInfo.settingConfig.tacticsUid
        if  tacticsUid  and tacticsUid ~= "" then  
            local BattleBookCtl = require("game.BattleBook.BattleBookCtl").getInstance()
            local bookInfo = BattleBookCtl:getBookInfoByUuid( tacticsUid )
            self.ui.m_formationLabel:setString(bookInfo.bookName)
            self.ui.m_formationLabel:setColor(cc.c3b(255, 255, 255))
           -- m_formationSpr
           local frame = CCLoadSprite:call("getSF", "zhanjishu_icon.png")
           if frame then
            self.ui.m_formationSpr:setSpriteFrame(frame)
           end

        else 
            self.ui.m_formationLabel:setString(getLang("550070"))  -- 550070=未配置
            self.ui.m_formationLabel:setColor(cc.c3b(150, 58, 58))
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
    self.ui.m_talentBg:setVisible(false)
    self.ui.m_nodeTalent:setVisible(true)
    local general = GlobalData:call("shared"):getProperty("generals")
    local generalInfo = table.firstvalue(general)
    local skillIndex = atoi(self.cellInfo.settingConfig.lordTalent)
    if generalInfo and skillIndex > 0 then
        self.ui.m_talentName:setString(getLang("660911")..tostring(skillIndex)) -- 660911 技能组
        self.ui.m_talentName:setColor(cc.c3b(255, 255, 255))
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
        self.ui.m_talentName:setColor(cc.c3b(150, 58, 58))
    end

    -- 神器
    local crownId = self.cellInfo.settingConfig.crownId
    if atoi(crownId) > 0 then
        self.ui.m_crownBgSpr:setVisible(false)
        self.ui.m_crownSpr:setVisible(true)
        local CrownManager = require("game.crown.CrownManager")
        local iconFrame = CCLoadSprite:call("getSF", CrownManager.getCrownSmallPic(crownId))
        if iconFrame then
            self.ui.m_crownSpr:setSpriteFrame(iconFrame)
        end

        local crownName = ""
        for k, crown in pairs(CrownManager.crown_list) do 
            if crown.crown_id == crownId then
                crownName = getLang(CrownManager.getCrownNameByClassAndId(crown.class, crown.crown_id))
                break
            end
        end
        self.ui.m_crownLabel:setString(crownName)
        self.ui.m_crownLabel:setColor(cc.c3b(255, 255, 255))
    else
        self.ui.m_crownBgSpr:setVisible(true)
        self.ui.m_crownSpr:setVisible(false)
        self.ui.m_crownLabel:setString(getLang("550070"))  -- 550070=未配置
        self.ui.m_crownLabel:setColor(cc.c3b(150, 58, 58))
    end

    if CCCommonUtilsForLua:isFunOpenByKey("crown_key_load_effect") then 
        self.ui.m_crownNode:setVisible(false)
    end

    -- 魔典
    local magicSkills = self.cellInfo.settingConfig.magicSkills
    if magicSkills and #magicSkills > 0 then
        for pos, magicId in ipairs(magicSkills) do
            if magicId and magicId ~= "" then
                self.m_magicBgSpr[pos]:setVisible(false)
                self.m_magicSpr[pos]:setVisible(true)

                local nametxt = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", magicId, "name")
                self.m_magicLabel[pos]:setString(getLang(nametxt))
                self.m_magicLabel[pos]:setColor(cc.c3b(255, 255, 255))

                local icon = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", magicId, "icon") .. ".png"
                local iconFrame = CCLoadSprite:call("getSF", icon)
                if iconFrame then
                    self.m_magicSpr[pos]:setSpriteFrame(iconFrame)
                end
            else
                self.m_magicBgSpr[pos]:setVisible(true)
                self.m_magicSpr[pos]:setVisible(false)
                self.m_magicLabel[pos]:setString(getLang("550070"))  -- 550070=未配置
                self.m_magicLabel[pos]:setColor(cc.c3b(150, 58, 58))
            end
        end
    else
        self.ui.m_magic1BgSpr:setVisible(true)
        self.ui.m_magic1Spr:setVisible(false)
        self.ui.m_magic1Label:setString(getLang("550070"))  -- 550070=未配置
        self.ui.m_magic1Label:setColor(cc.c3b(150, 58, 58))

        self.ui.m_magic2BgSpr:setVisible(true)
        self.ui.m_magic2Spr:setVisible(false)
        self.ui.m_magic2Label:setString(getLang("550070"))  -- 550070=未配置
        self.ui.m_magic2Label:setColor(cc.c3b(150, 58, 58))
    end

    -- 奇迹
    local wunder = self.cellInfo.settingConfig.wunder
    if wunder and wunder > 0 then
        self.ui.m_wunderBgSpr:setVisible(false)
        self.ui.m_wunderSpr:setVisible(true)
        if not self.m_wonderArr then
            local buildDict = CCCommonUtilsForLua:getGroupByKey("miracle_buff")
            local buildInfo = FunBuildController:call("getFunbuildForLua", FUN_BUILD_QIJI)
            local buildlevel = 0 -- 等级
            local starNum = 0 --  荣耀
            local buildIcon = ""
            if buildInfo then
                buildlevel = buildInfo:getProperty("level")
                starNum = buildInfo:getProperty("starNum")
            end

            self.m_wonderArr = {}
            for k,v in pairs(buildDict) do
                if v.type and v.type == "1" then -- type: 1 免费开启
                    self.m_wonderArr[tonumber(v.order)] = {
                        name = v.name,
                        icon = v.icon,
                    }
                end
            end
        end

        local wunderData = self.m_wonderArr[wunder]
        if wunderData then
            local iconFrame = CCLoadSprite:call("getSF", wunderData.icon)
            if iconFrame then
                self.ui.m_wunderSpr:setSpriteFrame(iconFrame)
            end
        end
        self.ui.m_wunderLabel:setString(getLang(wunderData.name))
        self.ui.m_wunderLabel:setColor(cc.c3b(255, 255, 255))
    else
        self.ui.m_wunderBgSpr:setVisible(true)
        self.ui.m_wunderSpr:setVisible(false)
        self.ui.m_wunderLabel:setString(getLang("550070"))  -- 550070=未配置
        self.ui.m_wunderLabel:setColor(cc.c3b(150, 58, 58))
    end
end

function QuickEquipmentMainCell_v2020:onEnter()
    registerScriptObserver(self, self.refreshCellName, 'QucikEquipmentCell:refresh')
    registerScriptObserver(self, self.refreshUseState, 'QuickEquipmentMainCell_LastUseIndex')
end

function QuickEquipmentMainCell_v2020:onExit()
    unregisterScriptObserver(self, 'QucikEquipmentCell:refresh')
    unregisterScriptObserver(self, 'QuickEquipmentMainCell_LastUseIndex')
end

function QuickEquipmentMainCell_v2020:onTouchBegan(x, y)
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

function QuickEquipmentMainCell_v2020:onTouchMoved(x, y)
    if self.touchType ~= 0 and ccpSquareDistance(self.startTouchPt, cc.p(x, y)) > touchDelta then
        self.touchType = 0
    end    
end

function QuickEquipmentMainCell_v2020:onTouchEnded(x, y)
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
function QuickEquipmentMainCell_v2020:onClickConfig()
    QuickEquipmentController_v2020.getInstance():setCurIndex(self.idx)
    local view = Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailView_v2020"):create(self.idx)
    PopupViewController:addPopupInView(view)
end

-- 切换 
function QuickEquipmentMainCell_v2020:onClickSwitch()
    if self.cellState == EquipCellColonmState.Nomal and QuickEquipmentController_v2020.getInstance():isCanChange(self.idx) then
        local function externFunc()
            cc.UserDefault:getInstance():setIntegerForKey("QuickEquipmentMainCell_LastUseIndex" .. utils.getSelfUid(), self.idx)
            cc.UserDefault:getInstance():flush()
            CCSafeNotificationCenter:postNotification("QuickEquipmentMainCell_LastUseIndex", CCInteger:create(self.idx))
        end

        -- 新增打点
        LogController:postEventLog("QuickEquipmentMainCell_v2020_Switch")
        QuickEquipmentController_v2020.getInstance():startReloadInfo(self.idx, externFunc)
    else
        LuaController:flyHint("", "", getLang("550070"))    -- 550070=未配置
    end
end

-- 购买栏位
function QuickEquipmentMainCell_v2020:onClickBuyCol()
    if self.cellState == EquipCellColonmState.CanBuy then
        if self.idx < 1 then
            return
        end

        local settingList = QuickEquipmentController_v2020.getInstance():getSettingList(self.idx-1)
        if settingList then
            -- 可以购买
            local function confirmFunc()
                QuickEquipmentController_v2020.getInstance():buyColumn(self.idx)
            end
            YesNoDialog:call("show", getLang("9500091", QuickEquipmentController_v2020.getInstance().v_groupPrice[self.idx], self.idx), cc.CallFunc:create(confirmFunc)) --9500091=是否确认花费{0}金币解锁一键切换第{1}个栏位？
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("52034841")) -- 52034841=请按顺序解锁栏位
        end
    elseif self.cellState == EquipCellColonmState.VipUnlock then
        --打开VIP
        local vipView = Drequire("game.Vip.VipDetailView"):create()
        PopupViewController:addPopupInView(vipView)
    end
end

return QuickEquipmentMainCell_v2020
