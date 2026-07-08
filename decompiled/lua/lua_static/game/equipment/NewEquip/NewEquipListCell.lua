-------------------------------------------- NewEquipListCell Start --------------------------------------------
local equipLabelHeight = 22
local addCellMax = 7

local NewEquipListCell = class("NewEquipListCell", function()
    return cc.Layer:create()
end)

function NewEquipListCell:create(idx)
    local ret = NewEquipListCell.new()
    Drequire("game.equipment.NewEquip.NewEquipListCell_ui"):create(ret)
    if ret:initView(idx) == false then
      return nil
    end
    return ret
end

function NewEquipListCell:initView(idx )
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function NewEquipListCell:refreshCell(info , idx)
	self.m_data = info
    if self.m_data then
        self.m_equipId = ""
        if self.m_data.id then
            self.m_equipId = self.m_data.id
        end
        --icon
        -- MyPrint("NewEquipListCell:refreshCell", self.m_equipId)
        -- local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", self.m_equipId)
        -- if not eInfo then return end 
        local bgStr = CCCommonUtilsForLua:call("getToolBgByColor", (tonumber(self.m_data.color)))
        local bg = CCLoadSprite:call("createSprite", tostring(bgStr))
        CCCommonUtilsForLua:call("setSpriteMaxSize", bg, 100, true)
        local suitIcon = CCLoadSprite:call("createSprite", self.m_data.icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
        self.ui.m_iconNode:removeAllChildren()
        if CCCommonUtilsForLua:getPropById(tostring(self.m_equipId), "suit_id") ~= "" and tonumber(CCCommonUtilsForLua:getPropById(tostring(self.m_equipId), "suit_id")) ~= 0 then
            self.ui.m_iconNode:addChild(bg)
        end
        if suitIcon then
    	    self.ui.m_iconNode:addChild(suitIcon)
            CCCommonUtilsForLua:call("setSpriteMaxSize", suitIcon, 100, true)
        end
        --title
        self.ui.m_nameLabel:setString(getLang(self.m_data.name))
        -- self.ui.m_typeLabel:setString(getLang(self.m_data.group_type))
        self.ui.m_lvLabel:setString(getLang("102272" , self.m_data.level))

        local color = tonumber(self.m_data.color)--self.m_equipId % 10
        if color == 0 then 
            self.ui.m_nameLabel:setColor(cc.c3b(199, 190, 179))
        end
        if color == 1 then 
            self.ui.m_nameLabel:setColor(cc.c3b(86, 229, 120))
        end
        if color == 2 then 
            self.ui.m_nameLabel:setColor(cc.c3b(69, 153, 248))
        end
        if color == 3 then 
            self.ui.m_nameLabel:setColor(cc.c3b(175, 73, 234))
        end
        if color == 4 then 
            self.ui.m_nameLabel:setColor(cc.c3b(232, 119, 31))
        end
        if color == 5 then 
            self.ui.m_nameLabel:setColor(cc.c3b(255, 182, 0))
        end



        --effect label
        self.m_labelData = {}
        if self.m_data.show1 then
            local tempData = {}
            tempData.title = self.m_data.show1
            tempData.num = self.m_data.num1
            tempData.para = self.m_data.para1
            tempData.color = tonumber(self.m_data.color)
            table.insert(self.m_labelData , tempData)
        end
        if self.m_data.show2 then
            local tempData = {}
            tempData.title = self.m_data.show2
            tempData.num = self.m_data.num2
            tempData.para = self.m_data.para2
            tempData.color = tonumber(self.m_data.color)
            table.insert(self.m_labelData , tempData)
        end
        if self.m_data.show3 then
            local tempData = {}
            tempData.title = self.m_data.show3
            tempData.num = self.m_data.num3
            tempData.para = self.m_data.para3
            tempData.color = tonumber(self.m_data.color)
            table.insert(self.m_labelData , tempData)
        end
        if self.m_data.show4 then
            local tempData = {}
            tempData.title = self.m_data.show4
            tempData.num = self.m_data.num4
            tempData.para = self.m_data.para4
            tempData.color = tonumber(self.m_data.color)
            table.insert(self.m_labelData , tempData)
        end
        if self.m_data.show5 then
            local tempData = {}
            tempData.title = self.m_data.show5
            tempData.num = self.m_data.num5
            tempData.para = self.m_data.para5
            tempData.color = tonumber(self.m_data.color)
            table.insert(self.m_labelData , tempData)
        end
        if self.m_data.show6 then
            local tempData = {}
            tempData.title = self.m_data.show6
            tempData.num = self.m_data.num6
            tempData.para = self.m_data.para6
            tempData.color = tonumber(self.m_data.color)
            table.insert(self.m_labelData , tempData)
        end
        if self.m_data.ran_num then
            for i=1,tonumber(self.m_data.ran_num) do
                local tempData = {}
                tempData.title = ""
                tempData.num = ""
                tempData.para = ""
                tempData.color = tonumber(self.m_data.color)
                table.insert(self.m_labelData , tempData)
            end
        end
        local viewSize = cc.size(400 ,154 )
        local bgSize = cc.size(624 , 240)
        local tempHeight = 0
        local prePosY = 32
        if self.m_data.labelNum > addCellMax then
            tempHeight = equipLabelHeight * (self.m_data.labelNum - addCellMax)
            viewSize.height = viewSize.height + tempHeight
            bgSize.height = bgSize.height + tempHeight
        end
        self.ui.m_listTableView:setContentSize(viewSize)
        self.ui.m_listTableView:setViewSize(viewSize)
        self.ui.m_listTableView:setPositionY(prePosY - tempHeight)
        self.ui.node_bg:setPositionY(tempHeight)
        self.ui.m_bgSprite1:setPreferredSize(bgSize)
        self.ui.m_bgSprite2:setPreferredSize(bgSize)

        self.ui:setTableViewDataSource("m_listTableView", self.m_labelData)
        self.ui.m_listTableView:setTouchEnabled(false)
        
        --colorMaterial
        self.m_colorNumData = {}

        if CCCommonUtilsForLua:isFunOpenByKey("new_equip_list_v1") then
            local materialCount = 0
            for i = 1, 5 do
                local tempMat = self.m_data["material"..tostring(i)]
                if self.m_data["material"..tostring(i)] then
                    materialCount = materialCount + 1
                    local matiData = string.split(tempMat , ";")
                    if matiData and #matiData > 0 and matiData[1] and matiData[2] then
                        if self:checkIsMaterialEnoughNew(matiData[1] ,  matiData[2]) then
                            table.insert(self.m_colorNumData, 1)
                        end
                    end
                end
            end

            if (self.m_colorNumData and #self.m_colorNumData < materialCount) or not self:checkIsEquipEnough() then
                self.ui.m_typeLabel:setString(getLang("119020"))
                if self.ui.m_tipsIcon then
                    self.ui.m_tipsIcon:setVisible(false)
                end
            else
                self.ui.m_typeLabel:setString(getLang(""))
                if self.ui.m_tipsIcon then
                    self.ui.m_tipsIcon:setVisible(true)
                end
            end
        else
            if self.m_data.material1 then
                local matiData = string.split(self.m_data.material1 , ";")
                if matiData and #matiData > 0 and matiData[1] and matiData[2] then
                    if self:checkIsMaterialEnough(matiData[1] ,  matiData[2]) then
                        table.insert(self.m_colorNumData , 1)
                    end
                end
            end
            if self.m_data.material2 then
                local matiData = string.split(self.m_data.material2 , ";")
                if matiData and #matiData > 0 and matiData[1] and matiData[2] then
                    if self:checkIsMaterialEnough(matiData[1] ,  matiData[2]) then
                        table.insert(self.m_colorNumData , 1)
                    end
                end
            end
            if self.m_data.material3 then
                local matiData = string.split(self.m_data.material3 , ";")
                if matiData and #matiData > 0 and matiData[1] and matiData[2] then
                    if self:checkIsMaterialEnough(matiData[1] ,  matiData[2]) then
                        table.insert(self.m_colorNumData , 1)
                    end
                end
            end
            if self.m_data.material4 then
                local matiData = string.split(self.m_data.material4 , ";")
                if matiData and #matiData > 0 and matiData[1] and matiData[2] then
                    if self:checkIsMaterialEnough(matiData[1] ,  matiData[2]) then
                        table.insert(self.m_colorNumData , 1)
                    end
                end
            end
            if self.m_data.material5 then
                local matiData = string.split(self.m_data.material5 , ";")
                if matiData and #matiData > 0 and matiData[1] and matiData[2] then
                    if self:checkIsMaterialEnough(matiData[1] ,  matiData[2]) then
                        table.insert(self.m_colorNumData , 1)
                    end
                end
            end

            if self.m_colorNumData and #self.m_colorNumData < 5 then
                self.ui.m_typeLabel:setString(getLang("119020"))
            else
                self.ui.m_typeLabel:setString(getLang(""))
            end    
        end

        for i=1,5-#self.m_colorNumData do
            table.insert(self.m_colorNumData , 0)
        end
        -- self.ui:setTableViewDataSource("m_colorTableView", self.m_colorNumData)
        self.ui.m_colorTableView:setTouchEnabled(false)
	end
    self.touchType = 0

    self.ui.m_colorTableView:setVisible(false)
    self.ui.m_typeLabel:setVisible(false)
    self.ui.m_pSuperiorLabel:setDimensions(85,0)
    self.ui.m_pSuperiorLabel:setLineBreakWithoutSpace(true)
    if self.m_data.no_forge == "2" then
        self.ui.m_pSuperiorLabel:setString(getLang("221040"))
        self.ui.m_pSprite20:setVisible(true)
        self.ui.m_pSuperiorLabel:setVisible(true)
    else
        if tonumber(self.m_data.superior) == 0 or nil == self.m_data.superior then
            self.ui.m_pSprite20:setVisible(false)
            self.ui.m_pSuperiorLabel:setVisible(false)
            -- self.ui.m_pSuperiorLabel:setString(getLang(""))
        else
            self.ui.m_pSprite20:setVisible(true)
            self.ui.m_pSuperiorLabel:setVisible(true)
            self.ui.m_pSuperiorLabel:setString(getLang("221029"))
        end
    end
end

function NewEquipListCell:checkIsEquipEnough()
    local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", atoi(self.m_equipId))
    if not eInfo then
        return false
    end 

    local costLevel = eInfo:call("getCostLv")
    if costLevel <= 0 then 
        return true
    end

    local myEquips = EquipmentController:call("getInstance"):call("FindEquipmentsByLv", costLevel, eInfo:call("getLevel"))
    local superior = tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_equipId), "superior"))
    local found = false
    for i = 1, #myEquips do
        local minfo = EquipmentController:call("getMyEquipInfoByUuid", myEquips[i])
        if minfo and (minfo:call("getBeOn") == false) and (minfo:call("getSite") ~= 6) then 
            if not (superior ~= 1 and tonumber(CCCommonUtilsForLua:call("getPropById", tostring(minfo:call("getEquipId")), "superior")) == 1) then
                found = true
                break
            end
        end
    end

    if not found then
        local myOnEquips = EquipmentController:call("getInstance"):call("FindOnEquipmentsByLv", costLevel, eInfo:call("getLevel"))
        for i = 1, #myOnEquips do 
            local minfo = EquipmentController:call("getMyEquipInfoByUuid", myOnEquips[i])
            if minfo and minfo:call("getBeOn") and (minfo:call("getSite") ~= 6) then 
                if not (superior ~= 1 and tonumber(CCCommonUtilsForLua:call("getPropById", tostring(minfo:call("getEquipId")), "superior")) == 1) then
                    found = true
                    break
                end
            end
        end
    end

    return found
end

function NewEquipListCell:checkIsMaterialEnoughNew(materialId, needCount)
    local tmpMateId = tonumber(materialId)
    local tmpNeedCount = tonumber(needCount)
    local mateToolInfo = ToolController:call("getToolInfoByIdForLua", tmpMateId)
    if tonumber(mateToolInfo:getProperty("type2")) == 999 then -- 图纸
        return mateToolInfo:call("getCNT") >= tmpNeedCount
    end

    for color = Color.GOLDEN, Color.WHITE , -1 do
        local curMateId = tmpMateId + color - 1
        curMateId = curMateId - tmpMateId % 10
        
        local toolInfo = ToolController:call("getToolInfoForLua", curMateId)
        if toolInfo then
            if toolInfo:call("getCNT") >= tmpNeedCount then
                return true
            end
        end
    end

    return false
end

function NewEquipListCell:checkIsMaterialEnough( materialId , num )
    local isEnough = false

        local toolInfo = ToolController:call("getToolInfoForLua", tonumber(materialId))
        if toolInfo == nil then
            MyPrint("HeroResetTalentCmd refresh fragmenttitem count fail with itemId "..tostring(materialId))
            return isEnough
        else
            local toolNum = toolInfo:call("getCNT")
            if toolNum < tonumber(num) then
                MyPrint("HeroResetTalentCmd refresh fragmenttitem count success with itemId "..tostring(materialId))
                return isEnough
            else
                isEnough = true
            end
        end
    return isEnough
end

function NewEquipListCell:onEnter()
end

function NewEquipListCell:onExit()
end

function NewEquipListCell:onTouchBegan(x, y)
    self.touchType = 0
    if (isTouchInside(self.ui.m_touchNode, x, y)) then
        if self.m_data.node then
            local touchPos = self:getParent():getParent():convertToNodeSpace(cc.p(x,y))
            local rect = self.m_data.node:getBoundingBox()
            if cc.rectContainsPoint(rect, touchPos) == true then 
                self.m_startTouchPt = cc.p(x, y)
                self.touchType = 1
                return true
            end
        else
            self.m_startTouchPt = cc.p(x, y)
            self.touchType = 1
            return true
        end
    end
    return false
end

function NewEquipListCell:onTouchMoved(x, y)    
    if self.touchType == 1 then
        if ccpSquareDistance(self.m_startTouchPt, cc.p(x, y)) > 100 then
            self.touchType = 0
        end
    end
end
function NewEquipListCell:onTouchEnded(x, y)
    if self.touchType ~= 1 then
        return
    end
    if self.m_equipId then
        if self.m_data.no_forge == "2" then
            local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tonumber(self.m_data.suit_id))
            PopupViewController:call("addPopupView", view)
        elseif self.m_data.reform == '2' then
            local view = Drequire('game.equipment.retrofit.EquipRetrofit'):create(self.m_data)
            PopupViewController:addPopupInView(view)
        else
            local vipView = Drequire("game.equipment.NewEquip.EquipmentCreateView"):create(tonumber(self.m_equipId))
            PopupViewController:addPopupInView(vipView)
            CCSafeNotificationCenter:postNotification("guide_index_change", CCString:create("FR2_1"))
        end
    end
end

-------------------------------------------- NewEquipListCell End --------------------------------------------

return NewEquipListCell
