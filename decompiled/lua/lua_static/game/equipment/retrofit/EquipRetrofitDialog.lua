
local EquipRetrofitDialog = class('EquipRetrofitDialog', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local RetrofitBase = Drequire('game.equipment.retrofit.RetrofitBase')
local CellHeight = 30
local From = {
    Fail = 0,
    Success = 1,
    Preview = 2,
}

function EquipRetrofitDialog:create(data, callback)
    local view = EquipRetrofitDialog.new()
    Drequire("game.equipment.retrofit.EquipRetrofitDialog_ui"):create(view, 0)
    if view:initView(data, callback) then
        return view
    end
end

function EquipRetrofitDialog:initView(params, callback)
    self.ui.m_titleLbl:setString(getLang('52045628'))
    self.callback = callback

    self.control = EquipRetrofitController:getInstance()
    self.retrofitModel = self.control:getRetrofitModel()
    self.m_params = params
    self.m_scrollview = Utils.createScrollView(self.ui.m_nodeList)

    -- local function onTouch(eventType, x, y)  
    --     self:call('closeSelf')
    -- end
    -- self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    -- self.ui.m_touchLayer:setTouchEnabled(true)
    self:updateView()
    return true
end

function EquipRetrofitDialog:updateView()
    RetrofitBase:createEquipIcon({parent = self.ui.m_nodeIcon, uuid = self.m_params.eUuid})
    RetrofitBase:setStrengthByUuid(self.ui.m_lblStrength, self.m_params.eUuid)
    RetrofitBase:setNameAndStrengthAndLvByUuid(self.ui.m_lblNum, self.m_params.eUuid)
    local equipInfo = EquipmentController:call("getMyEquipInfoByUuid", self.m_params.eUuid)
    self:updatePros(equipInfo, equipInfo)
    --套装宝石
    local suitIdsStr = equipInfo:call('getSuitIdsStr')
    local equipId = equipInfo:call('getEquipId')
    self:updateSuits(suitIdsStr, equipId)
end

function EquipRetrofitDialog:updateSuits(suitIdsStr, equipId)
    -- 套装宝石
    local suits = self.retrofitModel:getRetrofitSuits(suitIdsStr, equipId)
    local indexNum = 1
    for i,v in ipairs(suits) do
        self.ui['m_sprSuit'..i]:setVisible(false)
        if v.suitId ~= self.m_params.ban_suit then 
            local m_sprSuit = self.ui['m_sprSuit'..indexNum]
            -- m_sprSuit:setVisible(false)
            m_sprSuit:setVisible(not not v.suitId)
            if v.suitId then
                m_sprSuit:setSpriteFrame(CCLoadSprite:call("loadResource", v.suitCfg.icon..'.png'))
            end
            indexNum = indexNum + 1
        end
    end
    if GlobalDataCtr.checkIsGreenServer() then
        self.ui.m_nodeSuit:setVisible(CCCommonUtilsForLua:isFunOpenByKey("equipment_retrofit_suit_green"))
    end
end

function EquipRetrofitDialog:updatePros(oldEquip, newEquip)
    --属性
    local root = cc.Node:create()
    local equipInfo = oldEquip
    local showDias = equipInfo:getProperty("showDias") -- 基础+随机
    local baseCnt = equipInfo:getProperty("extraCount")    --基础加成数量
    local curCnt = sizen(showDias)                                   --当前加成数量
    local exCnt = tonumber(CCCommonUtilsForLua:call("getPropById", tostring(equipInfo:call('getEquipId')), "ran_num"))   --扩展属性总数
    if not exCnt then
        exCnt = 0
    end
    local canStrength = CCCommonUtilsForLua:isFunOpenByKey("equipment_strengthen") and equipInfo:call("getCanStrength")
    local curHeight = 0
    --基础属性部分
    local new_showDias = newEquip:getProperty("showDias") -- 基础+随机
    for i = 1, baseCnt do
        local strengthLevel = canStrength and equipInfo:call("getStrengthLevel") or 0
        local valueStr = newEquip:call("getBuffStr", i, strengthLevel)

        local normalNode = self:createNormalNode(new_showDias[i], valueStr)
        normalNode:setPosition(0, curHeight)
        root:addChild(normalNode)

        curHeight = curHeight - CellHeight
    end
    --已解锁扩展属性
    for i = baseCnt + 1, curCnt do
        local strengthLevel = canStrength and equipInfo:call("getStrengthLevel") or 0
        local valueStr = equipInfo:call("getBuffStr", i, strengthLevel)

        local unLockNode = self:createUnlockExtraNode(showDias[i], valueStr)
        unLockNode:setPosition(0, curHeight)
        root:addChild(unLockNode)

        curHeight = curHeight - CellHeight
    end

    --未解锁随机属性
    -- for i = curCnt + 1, baseCnt + exCnt do
    --     local lockedNode = self:createLockedExtraNode()
    --     lockedNode:setPosition(0, curHeight)
    --     root:addChild(lockedNode)

    --     curHeight = curHeight - CellHeight
    -- end
    
    -- 预览增加2条【随机属性？？？】显示
    -- 增加【套装改造（解锁）】显示
    local from = self.m_params.from
    if from == From.Preview or from == From.Success then
        --52376325=套装改造（解锁）
        --52376326=额外属性
        local extraAttributeData = {
            {desc = '52376326', value = '+???', color = cc.c3b(86, 229, 120)},
            {desc = '52376326', value = '+???', color = cc.c3b(86, 229, 120)},
            {desc = '52376325', value = '', color = cc.c3b(237, 213, 56)},
        }
        local openRetrofitSuits = self.control:isOpenRetrofitSuits()
        if not openRetrofitSuits then
            table.remove(extraAttributeData, 3)
        end
        local data = {}
        if CCCommonUtilsForLua:isFunOpenByKey("equipment_retrofit_advance") then
            local oldEquip = EquipmentController:call("getMyEquipInfoByUuid", self.m_params.eUuid)
            local newEquip = EquipmentController:call('getEquipInfoById', tonumber(self.m_params.equipId))
            if not oldEquip then
                oldEquip = newEquip
            end
            if oldEquip:call('getRetrofit') then 
                local retrofitModel = self.control:getRetrofitModel()
                local attrs = retrofitModel:getRetrofitAttributes(oldEquip:call('getRetrofitAttrStr'), oldEquip:call('getEquipId'))
                for i,v in ipairs(attrs) do
                    table.insert(data, {desc = '52376326', index = i, value = 'Lv.'..v.lv, color = cc.c3b(86, 229, 120)} )
                end

                if openRetrofitSuits then
                    local retrofitSuits = retrofitModel:getRetrofitSuits(oldEquip:call('getSuitIdsStr'), oldEquip:call('getEquipId'))
                    local indexNum = 1
                    for i,v in ipairs(retrofitSuits) do
                        local info = retrofitSuits[i]
                        if info.suitId and info.suitId ~= self.m_params.ban_suit then
                            local suitInfo = info.suitInfo
                            table.insert(data, {desc = '52376249', index = indexNum, value = suitInfo:call('getSuitIcon'), color = cc.c3b(86, 229, 120), type = "icon" })
                            indexNum = indexNum+1
                        end
                    end
                end
            else
                data = extraAttributeData
            end
        else
            data = extraAttributeData
        end
        for i,v in ipairs(data) do
            local normalNode = self:createNormalNode(v.desc, v.value, v.color, v.index, v.type)
            normalNode:setPosition(0, curHeight)
            root:addChild(normalNode)

            curHeight = curHeight - CellHeight
        end
    end

    local viewSize = self.m_scrollview:getViewSize()
    local contentSize = cc.size(viewSize.width, -curHeight)
    self.m_scrollview:setContentSize(contentSize)
    self.m_scrollview:addChild(root)
    root:setPositionY(-curHeight)
    self.m_scrollview:setContentOffset(ccp(0, viewSize.height-contentSize.height))

end

--[[
    生成基础属性加成节点
    param:
        desc  buff描述
        value buff数值
]]
function EquipRetrofitDialog:createNormalNode(desc, valueStr, color, index, type)
    color = color or ccc3(236, 220, 170)
    local rootNode = cc.Node:create()
    rootNode:setContentSize(cc.size(440, CellHeight))
    rootNode:setAnchorPoint(cc.p(0, 1))

    local descStr = _lang(desc)
    if index ~= nil then
        descStr = descStr..tostring(index)
    end
    local labelDesc = cc.Marquee:createFull(descStr, {x=0, y=0, width=300, height=25}, 18, 8, cc.MARQUEE_STYLE_LEFT, color, cc.TEXT_ALIGNMENT_LEFT, "Helvetica")
    labelDesc:setPositionX(20)
    rootNode:addChild(labelDesc)

    if string.isNilOrEmpty(type) then
        local labelVal = cc.LabelTTF:create()
        labelVal:setAnchorPoint(cc.p(0, 0.5))
        labelVal:setPosition(340, CellHeight / 2)
        labelVal:setFontSize(18)
        labelVal:setColor(color)
        labelVal:setString(valueStr)
        rootNode:addChild(labelVal)
    else
        local icon = CCLoadSprite:createSprite(string.format("%s.png",valueStr))
        icon:setAnchorPoint(cc.p(0, 0.5))
        icon:setPosition(340, CellHeight / 2)
        icon:setScale(0.3)
        rootNode:addChild(icon)
    end

    return rootNode
end

function EquipRetrofitDialog:createUnlockExtraNode(desc, valueStr)
    local rootNode = cc.Node:create()
    rootNode:setContentSize(cc.size(440, CellHeight))
    rootNode:setAnchorPoint(cc.p(0, 1))

    local labelDesc = cc.Marquee:createFull(_lang(desc), {x=0, y=0, width=300, height=25}, 18, 8, cc.MARQUEE_STYLE_LEFT, ccc3(66, 156, 224), cc.TEXT_ALIGNMENT_LEFT, "Helvetica")
    labelDesc:setPositionX(20)
    rootNode:addChild(labelDesc)

    local labelVal = cc.LabelTTF:create()
    labelVal:setAnchorPoint(cc.p(0, 0.5))
    labelVal:setPosition(340, CellHeight / 2)
    labelVal:setFontSize(18)
    labelVal:setColor(ccc3(66, 156, 224))
    labelVal:setString(valueStr)
    rootNode:addChild(labelVal)

    return rootNode
end

function EquipRetrofitDialog:onClickBag()
    -- 跳转到背包
    self:onClickClose()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("EquipmentBagView"), "name")
    dict:setObject(CCString:create("0"), "isFromWorkshop")
    dict:setObject(CCString:create("1"), "defaultTab")
    LuaController:call("openPopViewInLua", dict)
end

function EquipRetrofitDialog:onOKClick()
    if self.callback ~= nil then
        self.callback()
    end
    self:call('closeSelf')
end

function EquipRetrofitDialog:onNOClick()
    self:call('closeSelf')
end

return EquipRetrofitDialog