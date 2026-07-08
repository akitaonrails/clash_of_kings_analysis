--[[
	EquipmentSmeltCell
	装备熔炼界面Cell
--]]

local EquipmentSmeltCell = class("EquipmentSmeltCell",  cc.TableViewCell)

function EquipmentSmeltCell:create(info, idx, parentView)
    local view = EquipmentSmeltCell.new()
    Drequire("game.equipment.EquipmentSmelt.EquipmentSmeltCell_ui"):create(view, 0)
    if view ~= nil and view:initView(info, idx, parentView) then
        return view
    end
end


function EquipmentSmeltCell:initView(info, idx, parentView)
    CCLoadSprite:doResourceByCommonIndex(11, true)
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    CCLoadSprite:doResourceByCommonIndex(306, true)

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_rootLayer:setTouchEnabled(true)
    self.ui.m_rootLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_rootLayer:setSwallowsTouches(false)

    local maskSprite = CCLoadSprite:call("createSprite", "Items_icon_xuanzhong_1.png")
    maskSprite:setScale(1.65)
    self.ui.m_nodeSel1:addChild(maskSprite)

    self.m_parentView = parentView
    self:setData(info, idx)
    return true
end

function EquipmentSmeltCell:onTouchBegan(x, y)
    if touchInside(self.ui.m_rootLayer, x, y) and self.m_parentView.m_tableView:touchInside(x, y) then
        self.m_startTouchPt = cc.p(x, y)
        if self.m_info.extraData.type == 1 then
            self.m_parentView:onClickPreview(self.m_info)
        end
        return true
    end

    return false
end

function EquipmentSmeltCell:onTouchMoved(x, y)
    if (cc.pGetDistance(self.m_startTouchPt, cc.p(x, y)) > 10) then
        self.m_parentView:onCanclePreview()
    end
end

function EquipmentSmeltCell:onTouchEnded(x, y)
    if type(x) ~= "number" then
        return
    end

    if self.m_info.extraData.type == 1 then
        self.m_parentView:onCanclePreview()
    end

    if (cc.pGetDistance(self.m_startTouchPt, cc.p(x, y)) > 10) then
        return
    end

    if touchInside(self.ui.m_rootLayer, x, y) then
        -- 点击区域
        self:onSelect()
    end
end

function EquipmentSmeltCell:onSelect()
    if self.m_info.extraData.type == 1 then
        if not self.m_info.select and self.m_parentView:isSelectMaxCount() then
            local msg = string.format("%s(%d)", getLang("681292"), self.m_parentView.m_maxSelectCount) -- 681292=不能再加了，已达上限
            CCCommonUtilsForLua:call("flyHint", "", "", msg)
            return
        end
        self.m_info.select = not self.m_info.select
        self.ui.m_nodeSel1:setVisible(self.m_info.select)
        self.ui.m_selectSprite:setVisible(self.m_info.select)
        self.m_parentView:onSelectCell(self.m_info)
    else
        local view = Drequire("game.equipment.EquipmentSmelt.EquipmentSmeltSelectMaterialView"):create(self.m_info)
        PopupViewController:addPopupView(view)
    end
end

function EquipmentSmeltCell:setData(info, idx)
    self.m_info = info
    self.m_idx = idx

    self.ui.m_picNode1:removeAllChildren()
    self.ui.m_numLabel1:setString("")
    self.ui.m_itemNode1:setVisible(true)
    self.ui.m_barBG1:setVisible(false)
    self.ui.m_nodeSel1:setVisible(info.select or false)
    self.ui.m_selectSprite:setVisible(info.select or false)
    self.ui.m_carveSp1:setVisible(false)
    self.ui.m_strengthLevelSp1:setVisible(false)

    local picPath = ""
    local bgPath = ""
    local num = ""

    local rootPath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/skinparticle/"
    local path_plist = ""
    local path_lizi = ""
    local isUpPic = false
    local cnt = 0
    local color = -1
    local level = -1
    local dynamicRes = ""
    local isCanStrength = false

    -- 装备
    if info.extraData.type == 1 then
        -- 装备强化特效
        local parName = {
            {"", "", ""},
            {"zblan_1", "zblan_2", "zblan_lizi"},
            {"zbzi_1", "zbzi_2", "zbzi_lizi"},
            {"zbcheng_1", "zbcheng_2", "zbcheng_lizi"},
            {"zbjin_1", "zbjin_2", "zbjin_lizi"}
        }

        local equipUuidd = info.equipUuid
        local equipId = info.equipId
        local minfo = EquipmentController:call("getMyEquipInfoByUuid", equipUuidd)
        if minfo then
            -- 装备强化特效
            local s_color = info.color
            local strLv = minfo:call("getStrengthLevel")
            isCanStrength = minfo:call("getCanStrength") and CCCommonUtilsForLua:isFunOpenByKey("equipment_strengthen")
            if isCanStrength and s_color >= 2 and strLv >= 7 then
                if strLv < 10 then
                    path_plist = string.format("%s%s.plist", rootPath, parName[s_color][1])
                else
                    path_plist = string.format("%s%s.plist", rootPath, parName[s_color][2])
                    path_lizi = string.format("%s%s.plist", rootPath, parName[s_color][3])
                    isUpPic = true
                end
            end

            -- 强化等级
            local equipment_strengthen_level_show = CCCommonUtilsForLua:isFunOpenByKey("equipment_strengthen_level_show")
            if self.ui.m_strengthLevelSp1 then
                if equipment_strengthen_level_show then
                    if isCanStrength and strLv > 0 and strLv <= 10 then
                        local strLvPicPath = "equipment_strength_" .. CC_ITOA(strLv) .. ".png"
                        if self.ui.m_strengthLevelSp1 then
                            self.ui.m_strengthLevelSp1:setDisplayFrame(CCLoadSprite:loadResource(strLvPicPath))
                            self.ui.m_strengthLevelSp1:setVisible(true)
                        else
                            self.ui.m_strengthLevelSp1:setVisible(false)
                        end
                    end
                else
                    self.ui.m_strengthLevelSp1:setVisible(false)
                end
            end
        end

        dynamicRes = CCLoadSpriteType.CCLoadSpriteType_EQUIP
        local einfo = EquipmentController:call("getInstance"):call("getEquipInfoById", equipId) 
        if einfo then
            picPath = CCCommonUtilsForLua:call("getIcon", CC_ITOA(equipId))
            bgPath = CCCommonUtilsForLua:call("getToolBgByColor", info.equipData.color)
            color = info.equipData.color
        end

    else -- 材料
        dynamicRes = CCLoadSpriteType.CCLoadSpriteType_GOODS
        local toolInfo = ToolController:call("getToolInfoByIdForLua", atoi(info.materialID))
        cnt = toolInfo:call("getCNT")
        num = CC_CMDITOA(cnt)
        picPath = CCCommonUtilsForLua:call("getIcon", CC_ITOA(info.materialID))
        color = info.materialData:getProperty("color")
        bgPath = CCCommonUtilsForLua:call("getToolBgByColor", color)
    end

    local iconBg = CCLoadSprite:call("createSprite", bgPath)
    local pic = CCLoadSprite:call("createSprite", picPath, dynamicRes)
    CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 127,true)
    CCCommonUtilsForLua:setSpriteMaxSize(pic, 120,true)
            
    local _nodePic = nil
    local _labelNum = nil
    local _sprBarBg = nil
    
    local isLuaEquipIcon = CCCommonUtilsForLua:isFunOpenByKey("lua_equip_icon")
    if isLuaEquipIcon then
        _nodePic = self.ui.m_picNode1
        _labelNum = self.ui.m_numLabel1
        _sprBarBg = self.ui.m_barBG1
    else
        self.ui.m_picNode1:addChild(iconBg)
        if isCanStrength and path_plist ~= "" then
            if cc.FileUtils:getInstance():isFileExist(path_plist) then
                local pathPar = ParticleController:call("createParticleForLua", path_plist)
                self.ui.m_picNode1:addChild(pathPar)
            end

            if path_lizi ~= "" and cc.FileUtils:getInstance():isFileExist(path_lizi) then
                local liziPar = ParticleController:call("createParticleForLua", path_lizi)
                if isUpPic then
                    self.ui.m_picNode1:addChild(liziPar, 25)
                else
                    self.ui.m_picNode1:addChild(liziPar)
                end
            end
        end

        self.ui.m_numLabel1:setString(num)
        self.ui.m_numLabel1:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        self.ui.m_picNode1:addChild(pic)

        if cnt > 0 then
            self.ui.m_barBG1:setVisible(true)
        end
    end
    
    if isLuaEquipIcon then
        if info.extraData.type == 1 then
            --【Awen】lua装备图标
            Drequire("game.equipment.EquipmentIcon"):createByNodeAndData(_nodePic, {
                eUuid = info.equipUuid,
                size = 127,
                noStrengthLv = 1,
            })
        else
            _nodePic:addChild(iconBg)
            if isCanStrength and path_plist ~= "" then
                if cc.FileUtils:getInstance():isFileExist(path_plist) then
                    local pathPar = ParticleController:call("createParticleForLua", path_plist)
                    _nodePic:addChild(pathPar)
                end

                if path_lizi ~= "" and cc.FileUtils:getInstance():isFileExist(path_lizi) then
                    local liziPar = ParticleController:call("createParticleForLua", path_lizi)
                    if isUpPic then
                        _nodePic:addChild(liziPar, 25)
                    else
                        _nodePic:addChild(liziPar);
                    end
                end
            end
            _nodePic:addChild(pic)
        end
        
        _labelNum:setString(num)
        _labelNum:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)

        if cnt > 0 then
            _sprBarBg:setVisible(true)
        end
    end
end

return EquipmentSmeltCell
