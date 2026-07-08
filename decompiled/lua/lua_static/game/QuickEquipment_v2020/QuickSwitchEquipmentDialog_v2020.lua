--[[ 
    QuickSwitchEquipmentDialog_v2020
    快速切换装备对话框
 ]]
  
local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

local QuickSwitchEquipmentDialog_v2020 = class("QuickSwitchEquipmentDialog_v2020", function() return PopupBaseView:create() end)

function QuickSwitchEquipmentDialog_v2020.create(index)
	local view = QuickSwitchEquipmentDialog_v2020.new()
	Drequire("game.QuickEquipment_v2020.QuickSwitchEquipmentDialog_v2020_ui"):create(view)
	if view:initView(index) then
		return view
	end
end

function QuickSwitchEquipmentDialog_v2020:initView(index)
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    CCLoadSprite:call("loadDynamicResourceByName", "BattleBook_face")
    self.v_index = index
    self.v_controller = require("game.QuickEquipment_v2020.QuickSwitchEquipmentController_v2020").getInstance()
    self.v_data = self.v_controller:getDataByIndex(index)
    if nil == self.v_data then
        return
    end
	local function touchHandle( eventtype, x, y )
		if eventtype == "began" then
			return self:onTouchBegan(x, y)  
		elseif eventtype == "moved" then
			return self:onTouchMoved(x, y)  
		else 
            return self:onTouchEnded(x, y)  
		end
    end
	self:registerScriptTouchHandler(touchHandle)
    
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

    QuickEquipmentController_v2020.getInstance():initEquipDataV2()
    self.m_equipList = self:getEquipList()

    -- 660503=领主大人，您确定切换至{0}吗？
    self.ui.m_lableTitle:setString(getLang("660503", self.v_data.name))
    self.ui.m_labelName:setString(self.v_data.name)

    -- 阵法开，多一条配置
    self.m_maxConfigNum = 15

    local unconfig = self:getUnconfigedItemCnt()
    -- 正在使用的配置索引
    local lastUse = cc.UserDefault:getInstance():getIntegerForKey("QuickEquipmentMainCell_LastUseIndex" .. utils.getSelfUid(), 0)
    self.ui.m_btnOK:setEnabled(false)
    if index == lastUse then
        self.ui.m_labelState:setString(getLang("550077"))  -- 550077=激活中
        self.ui.m_labelState:setColor(cc.c3b(132, 233, 170))
    elseif unconfig ~= self.m_maxConfigNum then
        self.ui.m_labelState:setString(getLang("550069"))  -- 550069=空闲
        self.ui.m_labelState:setColor(cc.c3b(255, 255, 255))
        self.ui.m_btnOK:setEnabled(true)
    elseif unconfig == self.m_maxConfigNum then
        self.ui.m_labelState:setString(getLang("550070"))  -- 550070=未配置
        self.ui.m_labelState:setColor(cc.c3b(255, 35, 35))
    end

    local settingConfig = self.v_data.setting
    if settingConfig then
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
                    
                    -- 强化等级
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
        end

        -- 龙语显示
        local graphemeInfo = KnightTitleController:call("getKnightInfoById", tonumber(settingConfig.knightTitle))
        if graphemeInfo then
            local graphemeName = graphemeInfo:call("getName")
            self.ui.m_graphemeTTF:setString(getLang(graphemeName))
            self.ui.m_graphemeTTF:setColor(cc.c3b(255, 255, 255))
        else
            self.ui.m_graphemeTTF:setString(getLang("550070"))  -- 550070=未配置
            self.ui.m_graphemeTTF:setColor(cc.c3b(150, 58, 58))
        end

        -- 驻守龙显示
        local dragonUuid = settingConfig.dragonUuid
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

        -- 阵法显示
        local formationPage = tonumber(settingConfig.formationPage)
        local isformationPage = false 
        if formationPage and formationPage > 0 then
            isformationPage = true
            local control = require("game.formationTrain.FormationTrainCtr"):getInstance()
            local bagModel = control:getBagModel()
            local name = bagModel:getPageNameByIdx(formationPage)
            self.ui.m_formationLabel:setString(name)
            self.ui.m_formationLabel:setColor(cc.c3b(255, 255, 255))
        else
            self.ui.m_formationLabel:setString(getLang("550070"))  -- 550070=未配置
            self.ui.m_formationLabel:setColor(cc.c3b(150, 58, 58))
        end
        
        if not  isformationPage then   
            local tacticsUid =   settingConfig.tacticsUid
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

        -- 天赋
        self.ui.m_talentBg:setVisible(false)
        self.ui.m_nodeTalent:setVisible(true)
        local general = GlobalData:call("shared"):getProperty("generals")
        local generalInfo = table.firstvalue(general)
        local skillIndex = atoi(settingConfig.lordTalent)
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
        local crownId = settingConfig.crownId
        if crownId and crownId ~= "" then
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
        local magicSkills = settingConfig.magicSkills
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
        local wunder = settingConfig.wunder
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

    return true
end

-- 获取未配置的装备、龙等等条目的数量
function QuickSwitchEquipmentDialog_v2020:getUnconfigedItemCnt()
    local count = 0
    local settingConfig = self.v_data.setting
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

        if atoi(settingConfig.formationPage) <= 0 then
            count = count + 1
        end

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
function QuickSwitchEquipmentDialog_v2020:getEquipList()
    local equipList = {}
    if self.v_data.setting then
        QuickEquipmentController_v2020.getInstance():setCurIndex(self.v_index)
        local allEquipList = QuickEquipmentController_v2020.getInstance():getEquipData()
        if allEquipList then
            for i = 1, 7 do
                for key, equipData in pairs(allEquipList[i] or {}) do
                    if equipData and equipData.m_on and SettingListPlayerId == equipData.m_heroId then
                        equipList[i] = equipData.equipData
                        break
                    end
                end
            end
        end
    end
    return equipList
end

-- 点击配置
function QuickSwitchEquipmentDialog_v2020:onClickBtnConfig()
    PopupViewController:call("removeAllPopupView")
    QuickEquipmentController_v2020.getInstance():openUi()
end

-- 点击切换
function QuickSwitchEquipmentDialog_v2020:onClickBtnOK()
    -- 新增打点
    LogController:postEventLog("QuickSwitchEquipmentDialog_v2020_Switch")
    self.v_controller:setIndex(self.v_index, self.v_data)
    self:onClickBtnCancel()
end

-- 点击取消
function QuickSwitchEquipmentDialog_v2020:onClickBtnCancel()
    self:closeSelf()
end

-- 点击不再提示
function QuickSwitchEquipmentDialog_v2020:onClickBtnTip()
    -- 新增打点
    LogController:postEventLog("QuickSwitchEquipmentDialog_v2020_NotShow")
    self.ui.m_sprTip:setVisible(not self.ui.m_sprTip:isVisible())
    
    local _stamp = self.ui.m_sprTip:isVisible() and GlobalData:call("getTimeStamp") or 0
    cc.UserDefault:getInstance():setIntegerForKey("QuickSwitchEquipmentDialog_v2020", _stamp)
    CCUserDefault:sharedUserDefault():flush()
end

-- 点击前往
function QuickSwitchEquipmentDialog_v2020:onClickBtnGo()
    PopupViewController:call("removeAllPopupView")
    local view = Drequire("game.setting.InnerSettingView"):create()
    PopupViewController:call("addPopupInView", view)
end

function QuickSwitchEquipmentDialog_v2020:onTouchBegan(x, y)
    self.v_touchPos = cc.p(x,y)
    return true    
end
function QuickSwitchEquipmentDialog_v2020:onTouchMoved(x, y)
end

function QuickSwitchEquipmentDialog_v2020:onTouchEnded(x, y)
    if (not isTouchInside(self.ui.m_sprBg,x,y)) and 
        (not isTouchInside(self.ui.m_sprBg, self.v_touchPos.x, self.v_touchPos.y)) then
        self:onClickBtnCancel()
    end
end

return QuickSwitchEquipmentDialog_v2020
