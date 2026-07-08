--[[ 
    快速切换装备对话框
    2019.8.23   Awen
 ]]
local QuickSwitchEquipmentDialog = class("QuickSwitchEquipmentDialog", function() return PopupBaseView:create() end)

function QuickSwitchEquipmentDialog.create(index)
    Dprint('QuickSwitchEquipmentDialog.create')
	local view = QuickSwitchEquipmentDialog.new()
	Drequire("game.QuickEquipment.QuickSwitch.QuickSwitchEquipmentDialog_ui"):create(view)
	if view:initView(index) then
		return view
	end
end

function QuickSwitchEquipmentDialog:initView(index)
    Dprint('QuickSwitchEquipmentDialog:initView', index)
    self.v_index = index
    self.v_controller = require("game.QuickEquipment.QuickSwitch.QuickSwitchEquipmentController").getInstance()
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
    
    if CCCommonUtilsForLua:isFunOpenByKey("quick_equip_optimize") then
        QuickEquipmentController.getInstance():initEquipDataV2()
    end

    -- dump(self.v_data, 'QuickSwitchEquipmentDialog:initView')
    -- 660503=领主大人，您确定切换至{0}吗？
    self.ui.m_lableTitle:setString(getLang("660503", self.v_data.name))
    self.ui.m_labelName:setString(self.v_data.name)

    -- 阵法开，多一条配置
    self.m_maxConfigNum = 9
    if CCCommonUtilsForLua:isFunOpenByKey("new_onekey_change_array_on") and CCCommonUtilsForLua:isFunOpenByKey("aormation") then
        self.m_maxConfigNum = 10
    end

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

    local equipList = self:getEquipList() 
    -- dump(equipList, 'QuickSwitchEquipmentDialog:initView equipList')
    if self.v_data.setting then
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
                    Dprint('QuickEquipmentMainCell_v2:refreshItemShow equipId',equipId)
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
        local glassInfo = equipList[7]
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
        local graphemeInfo = KnightTitleController:call("getKnightInfoById", tonumber(self.v_data.setting.knight))
        if graphemeInfo then
            local graphemeName = graphemeInfo:call("getName")
            self.ui.m_graphemeTTF:setString(getLang(graphemeName))
            self.ui.m_graphemeTTF:setColor(cc.c3b(255, 255, 255))
        end
        -- 驻守龙显示
        local dragonInfo = DragonController:call("getDragonInfoByDragonBaseId",self.v_data.setting.dragonConfigId)
        if dragonInfo then
            local dragonName = dragonInfo:call("getName")
            self.ui.m_dragonTTF:setString(getLang(dragonName))
            self.ui.m_dragonTTF:setColor(cc.c3b(255, 255, 255))
            local picName = dragonInfo:call("getHeadPic")

            local spf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName)
            if spf then
                self.ui.m_dragonSpr:setSpriteFrame(spf)
                CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_dragonSpr, 48, true)
            end
        end
        -- 阵法显示
        if CCCommonUtilsForLua:isFunOpenByKey("new_onekey_change_array_on") then
            self.ui.m_nodeArray:setVisible(true)
            local tacticalName = CCCommonUtilsForLua:call("getPropByIdGroup", "Aormation_info", self.v_data.setting.aormationId, "name")
            if tacticalName == "" or tacticalName == nil then
                self.ui.m_arrayTTF:setString(getLang("550070"))   -- 550070=未配置
            else
                self.ui.m_arrayTTF:setString(getLang(tacticalName))
            end
        end
    end

    return true
end

-- 获取未配置的装备、龙等等条目的数量
function QuickSwitchEquipmentDialog:getUnconfigedItemCnt()
    if self.v_data.setting then
        local count = 0
        local itemCnt = 0
        for _,v in pairs(self:getEquipList()) do
            itemCnt = itemCnt + 1
        end    
        count = count + (7 - itemCnt)
        if self.v_data.setting.knight == nil or self.v_data.setting.knight == "" then
            count = count + 1
        end
        if self.v_data.setting.dragonConfigId == nil or self.v_data.setting.dragonConfigId == "" or self.v_data.setting.dragonConfigId == "0" then
            count = count + 1
        end
        if CCCommonUtilsForLua:isFunOpenByKey("new_onekey_change_array_on") then
            if self.v_data.setting.aormationId == nil or self.v_data.setting.aormationId == "" or self.v_data.setting.aormationId == "0" then
                count = count + 1
            end
        end
        return count
    else
        return self.m_maxConfigNum
    end
end

-- 获取已配置的装备列表
-- 前六个是装备，第七个是龙晶
function QuickSwitchEquipmentDialog:getEquipList()
    local equipList = {}
    if self.v_data.setting then
        QuickEquipmentController.getInstance():setCurIndex(self.v_index)
        local allEquipList = QuickEquipmentController.getInstance():getEquipData()
        for i = 1, 7 do
            for key, equipData in pairs(allEquipList[i]) do
                if equipData.m_on and self.v_data.setting.id == equipData.m_heroId then
                    equipList[i] = equipData.equipData
                    break
                end
            end
        end
    end
    return equipList
end

-- 点击配置
function QuickSwitchEquipmentDialog:onClickBtnConfig()
    PopupViewController:call("removeAllPopupView")
    QuickEquipmentController.getInstance():openUi()
end

-- 点击切换
function QuickSwitchEquipmentDialog:onClickBtnOK()
    Dprint('QuickSwitchEquipmentDialog:onClickBtnOK')
    self.v_controller:setIndex(self.v_index, self.v_data)
    self:onClickBtnCancel()
end

-- 点击取消
function QuickSwitchEquipmentDialog:onClickBtnCancel()
    Dprint('QuickSwitchEquipmentDialog:onClickBtnCancel')
    self:closeSelf()
end

-- 点击不再提示
function QuickSwitchEquipmentDialog:onClickBtnTip()
    self.ui.m_sprTip:setVisible(not self.ui.m_sprTip:isVisible())
    
    local _stamp = self.ui.m_sprTip:isVisible() and GlobalData:call("getTimeStamp") or 0
    Dprint('QuickSwitchEquipmentDialog:onClickBtnTip', _stamp, ActivityController:call("checkIsToday", _stamp))
    cc.UserDefault:getInstance():setIntegerForKey("QuickSwitchEquipmentDialog", _stamp)
    CCUserDefault:sharedUserDefault():flush()
end

-- 点击前往
function QuickSwitchEquipmentDialog:onClickBtnGo()
    PopupViewController:call("removeAllPopupView")
    local view = Drequire("game.setting.InnerSettingView"):create()
    PopupViewController:call("addPopupInView", view)
end

function QuickSwitchEquipmentDialog:onTouchBegan(x, y)
    self.v_touchPos = cc.p(x,y)
    return true    
end
function QuickSwitchEquipmentDialog:onTouchMoved(x, y)
end

function QuickSwitchEquipmentDialog:onTouchEnded(x, y)
    if (not isTouchInside(self.ui.m_sprBg,x,y)) and 
        (not isTouchInside(self.ui.m_sprBg, self.v_touchPos.x, self.v_touchPos.y)) then
        self:onClickBtnCancel()
    end
end

return QuickSwitchEquipmentDialog