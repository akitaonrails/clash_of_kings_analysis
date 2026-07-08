--[[
    EquipmentGemEquipInfoView_v2021
    装备详情界面
 ]]
local EquipmentGemEquipInfoView_v2021 = class("EquipmentGemEquipInfoView_v2021", PopupBaseView)

local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()
local CellHeight = 30

function EquipmentGemEquipInfoView_v2021:create(data)
    local view = EquipmentGemEquipInfoView_v2021.new()
    view.isPadScale = 1
    Drequire("game.equipment.gem.EquipmentGemEquipInfoView_v2021_ui"):create(view, 0)
    if view:initView(data) then
        return view
    end
end

function EquipmentGemEquipInfoView_v2021:initView(data)
    self:initData(data)
    self:registerTouchFuncs()
    if not self._equipInfo then
        return
    end

    if CCCommonUtilsForLua:isIosAndroidPad() then
        local ccbScale = self.ui.nodeccb:getScale()
        self.ui.m_bigBg:setScaleX(2.5 / ccbScale)
    end

    --隐藏分解
    self.ui.m_disNode:setVisible(false)
    self.ui.m_dis2Node:setVisible(false)
    self.ui.m_pScrollNode:setVisible(true)

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_composeBtn, _lang("119028"))           --119028=合成
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_upgradeBtn, _lang("5000030"))          --5000030=强化
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_destroyBtn, _lang("119052"))           --119052=分解
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_destroyConfirmBtn, _lang("111683"))    --111683=确认分解
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_destroyCancelBtn, _lang("cancel_btn_label"))     --111683=取消

    self.ui.m_msg1Label:setString(_lang("121987"))  --121987=已达最高级
    self.ui.m_disX:setString("X")
    self.ui.m_dis2X:setString("X")

    self._attrScrollView = cc.ScrollView:create(self.ui.m_pScrollNode:getContentSize())
    self._attrScrollView:setClippingToBounds(true)
    self._attrScrollView:setBounceable(true)
    self._attrScrollView:setAnchorPoint(cc.p(0, 0))
    self._attrScrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.ui.m_pScrollNode:addChild(self._attrScrollView)

    self._attrScrollLayer = cc.Layer:create()
    self._attrScrollLayer:ignoreAnchorPointForPosition(true)
    self._attrScrollView:setContainer(self._attrScrollLayer)

    if CCLoadSprite:call("loadDynamicResourceByName", "FormationTrainAuct_face") then
        self.ui.m_marqJump:setString(getLang("9461029"))
        if self:timeNotOpen() then 
            self.ui.m_btnJump:setVisible(false)
            self.ui.m_marqJump:setVisible(false)
        else
            self.ui.m_btnJump:setVisible(true)
            self.ui.m_marqJump:setVisible(true)
        end
    end

    self:refreshView()

    return true
end

function EquipmentGemEquipInfoView_v2021:initData(data)
    self._isAni = data.isAni
    self._uUid = data.eUuid
    self._allEquipIds = splitString(data.allEquipIds, ":")
    self._allEquipCnt = #self._allEquipIds

    self:refreshData()
    self:checkEquipIdx()
end

function EquipmentGemEquipInfoView_v2021:checkEquipIdx()
    for index, uuid in ipairs(self._allEquipIds) do
        if self._uUid == uuid then
            self._equipIdx = index
            break
        end
    end
end

function EquipmentGemEquipInfoView_v2021:changeEquip(uuid)
    --隐藏分解
    self.ui.m_disNode:setVisible(false)
    self.ui.m_dis2Node:setVisible(false)
    self.ui.m_pScrollNode:setVisible(true)
    self.ui.m_destroyConfirmBtn:setVisible(false)
    self.ui.m_destroyCancelBtn:setVisible(false)

    self._uUid = uuid
    self:refreshData()
    self:refreshView()
end

function EquipmentGemEquipInfoView_v2021:refreshData()
    self._equipInfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", self._uUid)
    self._equipId = self._equipInfo:call("getEquipId")
    self._canStrength = CCCommonUtilsForLua:isFunOpenByKey("equipment_strengthen") and self._equipInfo:call("getCanStrength")

    local extraCount = self._equipInfo:getProperty("extraCount")
    local showDias = self._equipInfo:getProperty("showDias")
    self._canRecast = isFunOpenByKey("equipment_reforge") and (sizen(showDias) - extraCount > 0)    --可重铸
end

function EquipmentGemEquipInfoView_v2021:refreshView()
    self:refreshData()

    if #self._allEquipIds > 1 then 
        self.ui.m_leftArrow:setVisible(true)
        self.ui.m_rightArrow:setVisible(true)
    else
        self.ui.m_leftArrow:setVisible(false)
        self.ui.m_rightArrow:setVisible(false)
    end

    if "1" == CCCommonUtilsForLua:getPropById(tostring(self._equipId), "no_decompose") then     --不可分解
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_destroyBtn, _lang("52034814")) --52034814=不可分解
        self.ui.m_destroyBtn:setEnabled(false)
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_destroyBtn, _lang("119052")) --119052=分解
        self.ui.m_destroyBtn:setEnabled(true)
    end

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_composeBtn, _lang("119028")) --119028=合成
    self.ui.m_composeBtn:setVisible(self._equipInfo:call("getColor") < 5) --是否已达最大等级

    --获取当前的强化等级
    local strengthLevel = self._equipInfo:call("getStrengthLevel")
    local maxLevel = EquipmentController:getMaxStrengthLevel(self._equipId)
    if strengthLevel >= maxLevel then
        self.ui.m_upgradeBtn:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_upgradeBtn, _lang("169843")) --169843=已达最大等级
    else
        self.ui.m_upgradeBtn:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_upgradeBtn, _lang("5000030")) --5000030=强化
    end

    --顶部装备icon部分
    local quality = self._equipInfo:call("getColor")
    local iconPath = CCCommonUtilsForLua:call("getIcon", tostring(self._equipId))
    local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", quality)
    
    local icon = CCLoadSprite:createSprite(iconPath, CCLoadSpriteType.CCLoadSpriteType_EQUIP)
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 100, true)
    local bg = CCLoadSprite:createSprite(bgPath)
    CCCommonUtilsForLua:setSpriteMaxSize(bg, 100, true)
    if self._equipInfo:call("getSite") ~= 6 then
        -- 强化等级
        local strengthLv = self._equipInfo:call("getStrengthLevel")
        if strengthLv > 0 and atoi(data.noStrengthLv) == 0 then
            local strLvPicName = string.format("equipment_strength_%d.png", strengthLv)
            if CCLoadSprite:call("getSF", strLvPicName) then
                local strengthSpr = CCLoadSprite:createSprite(strLvPicName)
                local size = icon:getContentSize()
                strengthSpr:setPositionY(size.height)
                icon:addChild(strengthSpr)
            end
        end
    end
    self.ui.m_picBGNode:removeAllChildren()
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_picBGNode:addChild(bg)
    self.ui.m_picNode:addChild(icon)
    self.ui.m_equipPowerNode:setVisible(true)
    local power = EquipmentController:call("getInstance"):call("getEquipPowerByUuid", self._uUid)
    self.ui.m_equipPowerLabel:setString(CC_CMDITOA(power))
    
    self.ui.m_suitBtn:setVisible(isFunOpenByKey("suit") and self._equipInfo:call("isSuitEquip"))
    self.ui.m_upgradeBtn:setVisible(self._canStrength)

    if not self._canStrength then
        self.ui.m_iconGroupNode:setPositionY(170)
        self.ui.m_iconGroupNode:setScale(1.2)
    else
        self.ui.m_iconGroupNode:setPositionY(198)
        self.ui.m_iconGroupNode:setScale(1)
    end

    self:addParticleOnPicNode()

    self.ui.m_name1Label:setColor(EquipmentGemController.getEquipNameColor(quality))

    --中间属性部分
    self.ui.m_msg2Label:setString(_lang("119056"))
    if "no" == self._equipInfo:call("getShowType") then
        self.ui.m_desLabel:setVisible(true)
        self.ui.m_desLabel:setString(_lang(self._equipInfo:call("getDes")))
    else
        self.ui.m_desLabel:setVisible(false)
        self:setAttributes()
    end

    --不可强化提示
    -- self.ui.m_msg1Label:setVisible(5 == quality)     --金色

    --底部按钮
    self.ui.m_recastBtn:setEnabled(self._canRecast)

    if self._equipInfo:call("getBeOn") then
        self.ui.m_mateBtn:setVisible(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_mateBtn, _lang("119003"))  --119003=卸下
    else
        self.ui.m_mateBtn:setVisible(false)
        -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_mateBtn, _lang("119002"))  --119002=装备
    end

    if 1 == self._equipInfo:call("getUniversal") then       --万能装备
        self:setLayoutUniversal()
    elseif self._equipInfo:call("isSuitEquip") then             --套装
        self:setLayoutSuit()
    else
        self:setLayoutNormal()
    end

    self:refreshPutSign()
end

function EquipmentGemEquipInfoView_v2021:setAttributes()
    local showDias = self._equipInfo:getProperty("showDias")
    local baseCnt = self._equipInfo:getProperty("extraCount")    --基础加成数量
    local curCnt = sizen(showDias)                                   --当前加成数量
    local exCnt = tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self._equipId), "ran_num"))   --扩展属性总数
    if not exCnt then
        exCnt = 0
    end

    self.ui.m_holeNode:retain()
    self.ui.m_holeNode:removeFromParent()
    self._attrScrollLayer:removeAllChildren()
    self._attrScrollLayer:addChild(self.ui.m_holeNode)      --todo 被删掉的宝石属性节点再加回来
    self.ui.m_holeNode:release()

    local viewSize = self.ui.m_pScrollNode:getContentSize()
    local containerHeight = CellHeight * curCnt + self.ui.m_holeNode:getContentSize().height
    self._attrScrollLayer:setContentSize(viewSize.width, containerHeight)
    self._attrScrollView:setContentOffset(cc.p(0, viewSize.height - containerHeight))
    self._attrScrollView:setTouchEnabled(viewSize.height < containerHeight)       --没超过长度时不滚动
    local curHeight = containerHeight

    --基础属性部分
    for i = 1, baseCnt do
        local strengthLevel = self._canStrength and self._equipInfo:call("getStrengthLevel") or 0
        local valueStr = self._equipInfo:call("getBuffStr", i, strengthLevel)

        local normalNode = self:createNormalNode(showDias[i], valueStr)
        normalNode:setPosition(0, curHeight)
        self._attrScrollLayer:addChild(normalNode)

        curHeight = curHeight - CellHeight
    end

    --已解锁扩展属性
    for i = baseCnt + 1, curCnt do
        local strengthLevel = self._canStrength and self._equipInfo:call("getStrengthLevel") or 0
        local valueStr = self._equipInfo:call("getBuffStr", i, strengthLevel)

        local unLockNode = self:createUnlockExtraNode(showDias[i], valueStr)
        unLockNode:setPosition(0, curHeight)
        self._attrScrollLayer:addChild(unLockNode)

        curHeight = curHeight - CellHeight
    end

    --未解锁随机属性
    for i = curCnt + 1, baseCnt + exCnt do
        local lockedNode = self:createLockedExtraNode()
        lockedNode:setPosition(0, curHeight)
        self._attrScrollLayer:addChild(lockedNode)

        curHeight = curHeight - CellHeight
    end

    curHeight = curHeight - CellHeight

    self.ui.m_recastBtn:retain()
    self.ui.m_recastBtn:removeFromParent()
    self._attrScrollLayer:addChild(self.ui.m_recastBtn)
    self.ui.m_recastBtn:setPosition(320, curHeight - CellHeight/2)
    self.ui.m_recastBtn:release()
    curHeight = curHeight - CellHeight*2

    --宝石提供属性
    self.ui.m_holeNode:setPositionY(curHeight)
    self:refreshGemHole()
end

--[[
    生成基础属性加成节点
    param:
        desc  buff描述
        value buff数值
]]
function EquipmentGemEquipInfoView_v2021:createNormalNode(desc, valueStr)
    local rootNode = cc.Node:create()
    rootNode:setContentSize(cc.size(640, CellHeight))
    rootNode:setAnchorPoint(cc.p(0, 1))

    local labelDesc = cc.Marquee:createFull(_lang(desc), {x=0, y=0, width=400, height=25}, 18, 8, cc.MARQUEE_STYLE_LEFT, ccc3(236, 220, 170), cc.TEXT_ALIGNMENT_LEFT, "Helvetica")
    labelDesc:setPositionX(60)
    rootNode:addChild(labelDesc)

    local labelVal = cc.LabelTTF:create()
    labelVal:setAnchorPoint(cc.p(1, 0.5))
    labelVal:setPosition(560, CellHeight / 2)
    labelVal:setFontSize(18)
    labelVal:setColor(ccc3(236, 220, 170))
    labelVal:setString(valueStr)
    rootNode:addChild(labelVal)

    return rootNode
end

function EquipmentGemEquipInfoView_v2021:createUnlockExtraNode(desc, valueStr)
    local rootNode = cc.Node:create()
    rootNode:setContentSize(cc.size(640, CellHeight))
    rootNode:setAnchorPoint(cc.p(0, 1))

    local labelDesc = cc.Marquee:createFull(_lang(desc), {x=0, y=0, width=400, height=25}, 18, 8, cc.MARQUEE_STYLE_LEFT, ccc3(66, 156, 224), cc.TEXT_ALIGNMENT_LEFT, "Helvetica")
    labelDesc:setPositionX(60)
    rootNode:addChild(labelDesc)

    local labelVal = cc.LabelTTF:create()
    labelVal:setAnchorPoint(cc.p(1, 0.5))
    labelVal:setPosition(560, CellHeight / 2)
    labelVal:setFontSize(18)
    labelVal:setColor(ccc3(66, 156, 224))
    labelVal:setString(valueStr)
    rootNode:addChild(labelVal)

    return rootNode
end

function EquipmentGemEquipInfoView_v2021:createLockedExtraNode()
    local rootNode = cc.Node:create()
    rootNode:setContentSize(cc.size(640, CellHeight))
    rootNode:setAnchorPoint(cc.p(0, 1))

    local labelDesc = cc.LabelTTF:create()
    labelDesc:setAnchorPoint(cc.p(0, 0.5))
    labelDesc:setPosition(140, CellHeight / 2)
    labelDesc:setFontSize(18)
    labelDesc:setColor(ccc3(201, 2, 1))
    labelDesc:setString(_lang("9310043"))       --随机属性
    rootNode:addChild(labelDesc)

    --扩展随机属性按钮
    local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "BG_tubiaoyuandi1.png"))
    btn:setPosition(480, CellHeight / 2)
    btn:setScale(0.5)
    btn:setPreferredSize(cc.size(50, 50))
    btn:addHandleOfControlEvent(function ( pSender )
        self:unLockExtraAttr()
    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    local addSpr = CCLoadSprite:call("createScale9Sprite", "ICON_jiahao.png")
    addSpr:setPosition(btn:getContentSize().width / 2, btn:getContentSize().height / 2 )
    btn:addChild(addSpr)
    rootNode:addChild(btn)

    return rootNode
end

--去扩展随机属性
function EquipmentGemEquipInfoView_v2021:unLockExtraAttr()
    local view = Drequire("game.equipment.NewEquip.NewEquipActiveView"):create(self._uUid)
    if view then
        PopupViewController:addPopupView(view)
    end
end

-- 刷新宝石
function EquipmentGemEquipInfoView_v2021:refreshGemHole()
    if 1 == self._equipInfo:call("getUniversal") then       --万能装备
        self.ui.m_holeNode:setVisible(false)
        return
    end

    local _eHole = {}
    local _eGems = {}
    if self._equipInfo then
        _eHole = EquipmentGemController:getEquipHoles(self._equipInfo:call("getHoles"))
        _eGems = EquipmentGemController:getEquipGems(self._equipInfo:call("getGems"))
    end

    local _isAll = true
    for i = 1, 3 do
        self.ui["m_nodeGem" .. i]:removeAllChildren()
        self.ui["m_betterSp" .. i]:setVisible(false)
        if _eHole[i] then
            CCCommonUtilsForLua:setSpriteGray(self.ui["m_sprGemBg" .. i], false)
            if _eGems[i] then
                self.ui["m_labelGemEffect" .. i]:setColor(cc.c3b(193, 167, 124))
                self.ui["m_labelGemEffect" .. i]:setString(getLang(_eGems[i].effect_dialog))
                local effectString, _ = EquipmentGemController:getGemEffectValue(_eGems[i], true)
                self.ui["m_labelGemEffectV" .. i]:setString(effectString)
                self.ui["m_nodeGemAdd" .. i]:setVisible(false)

                if _eGems[i].icon then
                    local _icon = CCLoadSprite:createSprite(string.format("%s.png", _eGems[i].icon))
                    CCCommonUtilsForLua:call('setSpriteMaxSize', _icon, 35)
                    self.ui["m_nodeGem" .. i]:addChild(_icon)
                end

                if EquipmentGemController:isBetterGemExist(_eGems[i], self._equipInfo:call("getSite")) then
                    self.ui["m_betterSp" .. i]:setVisible(true)
                end
            else
                self.ui["m_labelGemEffect" .. i]:setColor(cc.c3b(147, 147, 147))
                self.ui["m_labelGemEffect" .. i]:setString(getLang("221269")) --221269=未镶嵌
                self.ui["m_labelGemEffectV" .. i]:setString("")
                self.ui["m_nodeGemAdd" .. i]:setVisible(true)
                _isAll = false
            end
        else
            CCCommonUtilsForLua:setSpriteGray(self.ui["m_sprGemBg" .. i], true)
            self.ui["m_labelGemEffect" .. i]:setColor(cc.c3b(147, 147, 147))
            self.ui["m_labelGemEffect" .. i]:setString(getLang("221270")) --221270=未开孔
            self.ui["m_labelGemEffectV" .. i]:setString("")
            self.ui["m_nodeGemAdd" .. i]:setVisible(true)
            _isAll = false
        end
    end
    self.ui.m_nodeSwitch:setVisible(_isAll)

    local power = EquipmentController:call("getInstance"):call("getEquipPowerByUuid", self._uUid)
    self.ui.m_equipPowerLabel:setString(CC_CMDITOA(power))
end

function EquipmentGemEquipInfoView_v2021:setLayoutUniversal()
    self.ui.m_mateBtn:setVisible(false)
    self.ui.m_recastBtn:setVisible(false)
    self.ui.m_destroyBtn:setVisible(true)
    self.ui.m_composeBtn:setVisible(self._equipInfo:call("getColor") < 5)
    -- self.ui.m_destroyBtn:setPositionX(320 - 100)
    -- self.ui.m_composeBtn:setPositionX(320 + 100)

    local equipName = _lang(self._equipInfo:call("getName"))
    self.ui.m_name1Label:setString(equipName)

    self.ui.m_msg2Label:setString(_lang("108730"))      --说明
    self.ui.m_desLabel:setVisible(true)
    self.ui.m_desLabel:setString(_lang(self._equipInfo:call("getDes")))
end

function EquipmentGemEquipInfoView_v2021:setLayoutSuit()
    self.ui.m_mateBtn:setVisible(self._equipInfo:call("getBeOn"))
    self.ui.m_recastBtn:setVisible(FunOpenController:isShow("fun_reforge"))
    self.ui.m_composeBtn:setVisible(self._equipInfo:call("getColor") < 5)
    if isFunOpenByKey("equipment_breakup") then     --套装装备分解的开关(是不是没用了?)
        self.ui.m_destroyBtn:setVisible(true)
        -- self.ui.m_destroyBtn:setPositionX(320 - 198)
        -- self.ui.m_composeBtn:setPositionX(320 + 198)
    else
        self.ui.m_destroyBtn:setVisible(false)
        -- self.ui.m_mateBtn:setPositionX(320 - 100)
        -- self.ui.m_composeBtn:setPositionX(320 + 100)
    end

    local nameStr = self:getEquipNameStr()
    self.ui.m_name1Label:setString(nameStr)
end

function EquipmentGemEquipInfoView_v2021:setLayoutNormal()
    self.ui.m_mateBtn:setVisible(self._equipInfo:call("getBeOn"))
    self.ui.m_recastBtn:setVisible(FunOpenController:isShow("fun_reforge"))
    self.ui.m_destroyBtn:setVisible(true)
    self.ui.m_composeBtn:setVisible(self._equipInfo:call("getColor") < 5)
    -- self.ui.m_destroyBtn:setPositionX(320 - 198)
    -- self.ui.m_composeBtn:setPositionX(320 + 198)

    local nameStr = self:getEquipNameStr()
    self.ui.m_name1Label:setString(nameStr)
end

function EquipmentGemEquipInfoView_v2021:setLayoutDestroy()
    self.ui.m_mateBtn:setVisible(false)
    self.ui.m_recastBtn:setVisible(false)
    self.ui.m_destroyBtn:setVisible(false)
    self.ui.m_composeBtn:setVisible(false)
    self.ui.m_upgradeBtn:setVisible(false)
    self.ui.m_pScrollNode:setVisible(false)
    self.ui.m_msg1Label:setVisible(false)
    self.ui.m_desLabel:setVisible(false)
    self.ui.m_destroyConfirmBtn:setVisible(true)
    self.ui.m_destroyCancelBtn:setVisible(true)
    self.ui.m_disNode:setVisible(true)

    --装备的品质
    local colorName = CCCommonUtilsForLua:call("getColorName", self._equipInfo:call("getColor"))

    --分解产物节点1的icon
    local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", self._equipInfo:call("getColor"))
    local bg = CCLoadSprite:createSprite(bgPath)
    CCCommonUtilsForLua:setSpriteMaxSize(bg, 40, true)
    local icon = CCLoadSprite:createSprite("equip_dis_wenhao.png")
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 40, true)
    self.ui.m_disSubNode:addChild(bg)
    self.ui.m_disSubNode:addChild(icon)

    --判断是不是特殊情况
    local showKey = "eq" .. self._equipInfo:call("getSite")
    local findShowKey = FunBuildController:call("IsHaveRecordeByKey", showKey)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local isRegTimeOK = EquipmentController:call("getInstance"):getProperty("m_regTimeLimit")
                    > playerInfo:getProperty("regTime")
    local isSpecial = (0 == self._equipInfo:call("getUniversal")) and 
                        (not findShowKey or 43==self._equipInfo:call("getLevel")) and isRegTimeOK

    --根据分解的装备类型给出分解产物提示信息
    if self._equipInfo:call("isSuitEquip") then         --套装分解ui
        self.ui.m_disText:setString(_lang("190064"))
        self.ui.m_disCount:setString("")
        self.ui.m_cntWenhao:setVisible(true)
    elseif isSpecial then                               --特殊分解(看不懂，从C翻译的)
        local drawingInfoStr = CCCommonUtilsForLua:getPropById(tostring(self._equipId), "drawing")
        local drawingInfo = string.split(drawingInfoStr, ";")
        if drawingInfo and #drawingInfo >= 2 then
            self.ui.m_dis2Node:setVisible(true)

            ToolController:call("getToolInfoByIdForLua", tonumber(drawingInfo[1]))
            local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(drawingInfo[1]))
            local icon2Path = CCCommonUtilsForLua:call("getIcon", drawingInfo[1])
            local bg2Path = CCCommonUtilsForLua:call("getToolBgByColor", toolInfo:getProperty("color"))
            local icon2 = CCLoadSprite:createSprite(icon2Path)
            CCCommonUtilsForLua:setSpriteMaxSize(icon2, 40, true)
            local bg2 = CCLoadSprite:createSprite(bg2Path)
            CCCommonUtilsForLua:setSpriteMaxSize(bg2, 40, true)
            self.ui.m_dis2SubNode:addChild(bg2)
            self.ui.m_dis2SubNode:addChild(icon2)

            local tuzhinum = tonumber(drawingInfo[2])
            if 43 == self._equipInfo:call("getLevel") then
                if not findShowKey then
                    tuzhinum = tuzhinum + EquipmentController:call("getFirstTuzhiGiftNum")
                else
                    tuzhinum = EquipmentController:call("getFirstTuzhiGiftNum")
                end
            end
            self.ui.m_dis2Count:setString(tostring(tuzhinum))
            
            if not findShowKey then
                --首次分解该部件可随机分解为{0}个{1}材料和{2}个{3}
                local str = _lang_4("123512", tostring(self._equipInfo:call("getBreak_up")), colorName
                                            , tostring(tuzhinum), toolInfo:call("getName"))
                self.ui.m_disText:setString(_lang_4("123512", tostring(self._equipInfo:call("getBreak_up")), colorName
                                            , tostring(tuzhinum), toolInfo:call("getName")))
            elseif 43 == self._equipInfo:call("getLevel") then
                --可随机分解为{0}个{1}材料和{2}个{3}
                self.ui.m_disText:setString(_lang_4("123513", tostring(self._equipInfo:call("getBreak_up")), colorName
                                            , tostring(tuzhinum), toolInfo:call("getName")))
            end
        end
    else                                                --普通分解ui
        local count = self._equipInfo:call("getBreak_up") * self:getBreakRate()
        self.ui.m_disText:setString(_lang_2("111682", tostring(count), tostring(colorName)))
        self.ui.m_disCount:setString(count)
        self.ui.m_cntWenhao:setVisible(false)
    end

    --缩放动画
    local scaleAnim = cc.Sequence:create(cc.ScaleTo:create(0.1, 1.6), cc.ScaleTo:create(0.1, 1))
    self.ui.m_disSubNode:runAction(scaleAnim)

    local anim = cc.Sequence:create(cc.DelayTime:create(0.2), cc.ScaleBy:create(0.1, 1.6), cc.ScaleBy:create(0.1, 1 / 1.6))
    if self._equipInfo:call("isSuitEquip") then
        self.ui.m_cntWenhao:runAction(anim)
    else
        self.ui.m_disCount:runAction(anim)
    end

    if self.ui.m_dis2Node:isVisible() then
        local scaleAnim = cc.Sequence:create(cc.ScaleTo:create(0.1, 1.6), cc.ScaleTo:create(0.1, 1))
        self.ui.m_dis2SubNode:runAction(scaleAnim)
        local anim = cc.Sequence:create(cc.DelayTime:create(0.2), cc.ScaleBy:create(0.1, 1.6),
            cc.ScaleBy:create(0.1, 1 / 1.6))
        self.ui.m_dis2Count:runAction(anim)
    end
end

function EquipmentGemEquipInfoView_v2021:refreshPutSign()
    if self._equipInfo:call("getBeOn") then
        local heroId = self._equipInfo:call("getHeroId")
        if heroId ~= "" then
            local pic = HeroManager.createHeroHead(heroId)
            pic:setAnchorPoint(ccp(0.5, 0.5))
            pic:setScale(0.4)
            self.ui.m_heroPicNode:removeAllChildren()
            self.ui.m_heroPicNode:addChild(pic)

            self.ui.m_yesSp:setVisible(false)
            self.ui.m_heroNode:setVisible(true)
        else
            local lordPic = CCLoadSprite:createSprite(GlobalData:call("shared"):getProperty("playerInfo"):call("getPic"))    -- 领主头像
            if lordPic then
                self.ui.m_heroPicNode:removeAllChildren()
                self.ui.m_heroPicNode:addChild(lordPic)
                lordPic:setScale(0.3)
                self.ui.m_yesSp:setVisible(false)
                self.ui.m_heroNode:setVisible(true)
            else
                self.ui.m_yesSp:setVisible(true)
                self.ui.m_heroNode:setVisible(false)
            end
        end
    else
        self.ui.m_yesSp:setVisible(false)
        self.ui.m_heroNode:setVisible(false)
    end
end

function EquipmentGemEquipInfoView_v2021:onEnter()
    self:setTitleName(_lang("119051"))  --119051=装备详情
    self:call("showCloseBtn", true)

    registerScriptObserver(self, self.onDestroySuccess, "equip.bag.show.des")
    registerScriptObserver(self, self.refreshView, "equipInfoView.refresh")

    self:refreshView()
end

function EquipmentGemEquipInfoView_v2021:playBombEff()
    -- local bgWidth = 120
    -- local m_playNode = CCNode:create()
    -- self.ui.m_rationNode:addChild(m_playNode)
    -- local playBg = CCLoadSprite:call("createSprite", "Items_icon_kuang.png")
    -- CCCommonUtilsForLua:setSpriteMaxSize(playBg, bgWidth, true)
    -- m_playNode:addChild(playBg)
    
    -- local color = tonumber(self._equipInfo:call("getColor"))
end

function EquipmentGemEquipInfoView_v2021:addParticleOnPicNode()
    self.ui.m_particle:removeAllChildren()
    self.ui.m_particleFront:removeAllChildren()

    local rootPath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/skinparticle/"
    local color = self._equipInfo:call("getColor")
    local strLv = self._canStrength and self._equipInfo:call("getStrengthLevel") or 0
    local parName = {
        [2] = {"zblan_1","zblan_2","zblan_lizi"},
        [3] = {"zbzi_1","zbzi_2","zbzi_lizi"},
        [4] = {"zbcheng_1","zbcheng_2","zbcheng_lizi"},
        [5] = {"zbjin_1","zbjin_2","zbjin_lizi"},
    }
    if self._canStrength and color >= 2 and strLv >= 7 then
        local path_plist = nil
        local path_lizi = nil
        
        if strLv < 10 then
            path_plist = string.format("%s%s.plist", rootPath, parName[color][1])
        else
            path_plist = string.format("%s%s.plist", rootPath, parName[color][2])
            path_lizi = string.format("%s%s.plist", rootPath, parName[color][3])
        end
        
        if cc.FileUtils:getInstance():isFileExist(path_plist) then
            local pathPar = ParticleController:call("createParticleForLua", path_plist)
            self.ui.m_particle:addChild(pathPar)
        end
        
        if path_lizi  and cc.FileUtils:getInstance():isFileExist(path_lizi) then
            local liziPar = ParticleController:call("createParticleForLua", path_lizi)
            self.ui.m_particleFront:addChild(liziPar)
        end
    end
end

function EquipmentGemEquipInfoView_v2021:getEquipNameStr()
    local nameStr = _lang(self._equipInfo:call("getName"))
    if self._canStrength then
        local strengthLv = self._equipInfo:call("getStrengthLevel")
        if strengthLv and strengthLv > 0 then
            nameStr = string.format("%s+%d", nameStr, strengthLv)
        end
    end

    local equipLv = self._equipInfo:call("getLevel")
    nameStr = string.format("%s   %s%d", nameStr, _lang("102203"), equipLv)     --102203=等级

    return nameStr
end

function EquipmentGemEquipInfoView_v2021:onClickUpgradeBtn()
    local view = Drequire("game.equipment.EquipmentUpgrade.EquipmentStrengthView"):create(self._uUid)
    PopupViewController:addPopupView(view)
end

function EquipmentGemEquipInfoView_v2021:onClickComposeBtn()
    if self._equipInfo:call("getBeOn") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("111748"))
    elseif 5 == self._equipInfo:call("getColor") then       --最高品质
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("121987"))
    else
        local key = EquipmentController:call("getInstance"):getProperty("m_equipComposeKey")
        if self:isComposeFunOpen() then
            print(composeOpen, "composeOpen")
            PopupViewController:call("goBackPopupView")

            local dict = CCDictionary:create()
            dict:setObject(CCString:create(self._uUid), "uuid")
            dict:setObject(CCString:create("EquipComposeView"), "name")
            LuaController:call("openPopViewInLua", dict)
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("111753"))  --装备合成功能暂时关闭，即日开放
        end
    end
end

function EquipmentGemEquipInfoView_v2021:onClickMateBtn()
    if self._equipInfo:call("getBeOn") then
        EquipmentController:call("startTakeOffEquipment", self._uUid)
    else
        return
        -- local curUUid = EquipmentController:call("FindOnEquipBySite", self._equipInfo:call("getSite"))
        -- EquipmentController:call("startPutOnEquipment", self._uUid, curUUid)
    end

    PopupViewController:call("goBackPopupView")
end

function EquipmentGemEquipInfoView_v2021:onClickRecastBtn()
    if self._canRecast then          --重铸
        if self._equipInfo:call("getBeOn") then
            local heroId = self._equipInfo:call("getHeroId")
            if "" ~= heroId then
                local heroInfo = HeroManager.getHeroInfoById(heroId)
                if heroInfo and 3 == heroInfo.state then
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("221056"))  --221056=穿此装备的英雄正在出征中，无法重铸装备，请稍后再试。
                    return
                end
            end
        end

        local view = open_EquipmentRecastViewByKey(self._uUid)
        PopupViewController:addPopupInView(view)
    end
end

function EquipmentGemEquipInfoView_v2021:onClickSuitBtn()
    if self._equipInfo:call("isSuitEquip") then
        local suitId = self._equipInfo:call("getSuitId")
        local heroId = self._equipInfo:call("getHeroId")
        PopupViewController:call("goBackPopupView")
        EquipmentController:openSuitDetail(suitId, heroId)
    end
end

function EquipmentGemEquipInfoView_v2021:onClickDestroyBtn()
    if "1" == CCCommonUtilsForLua:getPropById(tostring(self._equipId), "no_decompose") then     --不可分解
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("221042"))
    elseif self._equipInfo:call("getBeOn") then                                                 --正在穿戴
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("111748"))
    elseif self._equipInfo:call("getGems") ~= "" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("221345"))  --221345=分解失败，请先取出宝石再次尝试！
    else
        self:setLayoutDestroy()
    end
end

function EquipmentGemEquipInfoView_v2021:onClickDestroyConfirmBtn()
    if self._equipInfo:call("isSuitEquip") then
        local callBack = function() self:lastDestory() end
        YesNoDialog:show(_lang("168048"), callBack)
    else
        self:lastDestory()
    end
end

function EquipmentGemEquipInfoView_v2021:onClickDestroyCancelBtn()
    self.ui.m_disNode:setVisible(false)
    self.ui.m_dis2Node:setVisible(false)
    self.ui.m_pScrollNode:setVisible(true)
    self.ui.m_destroyConfirmBtn:setVisible(false)
    self.ui.m_destroyCancelBtn:setVisible(false)
    self:refreshView()
end

function EquipmentGemEquipInfoView_v2021:lastDestory()
    local confirmFunc = function()
        EquipmentController:call("startDesEquipment", self._uUid)
    end

    if self._equipInfo:call("getStrengthLevel") > 0 then
        YesNoDialog:show(_lang("221212"), confirmFunc)
    else
        confirmFunc()
    end
end

function EquipmentGemEquipInfoView_v2021:getBreakRate()
    local baseCnt = self._equipInfo:getProperty("extraCount")    --基础加成数量
    local curCnt = sizen(self._equipInfo:getProperty("showDias"))    --当前加成数量
    local expandedCnt = curCnt - baseCnt         --已扩展属性的数量
    local equipmentCombineK7 = EquipmentController:call("getInstance"):getProperty("m_equipmentCombineK7")
    if equipmentCombineK7 then
        local tempStrTable = string.split(equipmentCombineK7, "|")
        for k, v in ipairs(tempStrTable) do         --"已扩展属性;breakrate|...;..."
            local temp = string.split(v, ";")
            if 2 == #temp and expandedCnt == tonumber(temp[1]) then
                return tonumber(temp[2])
            end
        end
    end

    return 1
end

--分解成功后回退到储物箱，展示分解产物
function EquipmentGemEquipInfoView_v2021:onDestroySuccess(msgStr)
    -- local msgStr = tolua.cast(obj, "CCString"):getCString()
    PopupViewController:call("goBackPopupView")

    local dict = CCDictionary:create()
    dict:setObject(msgStr, "msgStr")
    dict:setObject(CCString:create("EquipBreakItemView"), "name")
    LuaController:call("openPopViewInLua", dict)
end

--判断装备合成功能是否打开：  0 -- 关， 1 -- 开   或者根据版本号判断
function EquipmentGemEquipInfoView_v2021:isComposeFunOpen(key)
    local isOpen = true
    if "0" == key then
        isOpen = false
    elseif key and "" ~= key and not CCCommonUtilsForLua:call("checkVersion", key) then
        isOpen = false
    end

    return isOpen
end

function EquipmentGemEquipInfoView_v2021:onExit()
    unregisterScriptObserver(self, "equip.bag.show.des")
    unregisterScriptObserver(self, "equipInfoView.refresh")
end

function EquipmentGemEquipInfoView_v2021:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    return isTouchInsideVis(self.ui.m_bgGems, x, y)
end

function EquipmentGemEquipInfoView_v2021:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function EquipmentGemEquipInfoView_v2021:onTouchEnded(x, y)
    if self.touchMoved then
        return 
    end

    EquipmentGemController:openInlayView({uuid=self._uUid})
end


function EquipmentGemEquipInfoView_v2021:onTipBtnClick()

end

function EquipmentGemEquipInfoView_v2021:onLeftBtnClick()
    self._equipIdx = self._equipIdx - 1
    if self._equipIdx < 1 then
        self._equipIdx = self._allEquipCnt
    end
    self:changeEquip(self._allEquipIds[self._equipIdx])
end

function EquipmentGemEquipInfoView_v2021:onRightBtnClick()
    self._equipIdx = self._equipIdx + 1
    if self._equipIdx > self._allEquipCnt then
        self._equipIdx = 1
    end
    self:changeEquip(self._allEquipIds[self._equipIdx])
end

function EquipmentGemEquipInfoView_v2021:onClickBtnJump()
    local view = Drequire("game.activity.EquipUpgradeCarnival.EquipUpgradeCarnivalView"):create()
    PopupViewController:call("addPopupInView", view)
end

function EquipmentGemEquipInfoView_v2021:getActId()
    return "57403"
end

function EquipmentGemEquipInfoView_v2021:timeNotOpen()
    local actId = self:getActId()
    return not ActivityController.getInstance():isActivityOpenWithTime(actId)
end

return EquipmentGemEquipInfoView_v2021