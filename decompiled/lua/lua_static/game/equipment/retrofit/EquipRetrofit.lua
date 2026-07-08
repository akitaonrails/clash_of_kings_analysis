-- @Author: yanwei
-- @Date: 2022-01-05 11:11:36
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-01-05 11:11:36
-- 装备改造
local EquipRetrofit = class('EquipRetrofit', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local RetrofitBase = Drequire('game.equipment.retrofit.RetrofitBase')
local EquipRetrofitCell = class('EquipRetrofitCell', cc.Node)

function EquipRetrofit:create(equipData)
    CCLoadSprite:call("loadDynamicResourceByName", "GoldenGift_face")
    CCLoadSprite:call("loadDynamicResourceByName", "equipment_retrofit")
    local view = EquipRetrofit.new()
    Drequire("game.equipment.retrofit.EquipRetrofit_ui"):create(view, 0)
    if view:initView(equipData) then
        return view
    end
end

function EquipRetrofit:initView(equipData)
    -- body
    self.control = EquipRetrofitController:getInstance()
    self.retrofitModel = self.control:getRetrofitModel()
    self.m_equipData = equipData --将要合成的装备
    self.m_equipInfo = EquipmentController:call('getEquipInfoById', tonumber(equipData.id))
    self.m_retrofitCost = self.retrofitModel:getRetrofitCost(self.m_equipData.id) --所需道具
    self.m_retrofitCells = nil --所需道具
    self.ban_suit = equipData.ban_suit

    self.ui.m_lblTips:setString(getLang('52376256')) -- 52376256=tips:失败时返还旧装备

    self.ui.m_sprAddIcon1:setVisible(not CCCommonUtilsForLua:isFunOpenByKey("equipment_retrofit_advance"))
    self.ui.m_sprAddIcon2:setVisible(not CCCommonUtilsForLua:isFunOpenByKey("equipment_retrofit_advance"))
    return true
end

function EquipRetrofit:updateView()
    -- refresh
    self:updateNewEquip()
    self:updateItems()
    -- 装备选择
    if self.m_popSelect then
        self.m_popSelect:hide()
    end
end

function EquipRetrofit:updateNewEquip()
    -- 新装备
    local equips = self.m_retrofitCost.equips
    local eUuid = equips.eUuid
    local suitIdsStr = ''
    local equipId = self.m_equipData.id
    if eUuid then
        RetrofitBase:setStrengthByUuid(self.ui.m_lblStrength, eUuid)
        local equipInfo = EquipmentController:call("getMyEquipInfoByUuid", eUuid)
        local newInfo = EquipmentController:call('getEquipInfoById', tonumber(self.m_equipData.id))
        local equipColor = equipInfo:call('getColor')
        local color = EquipmentController:getEquipShowColor(equipColor)
        local strength = equipInfo:call('getStrengthLevel')
        local name = getLang(newInfo:call('getName'))
        local level = equipInfo:call('getLevel')
        RetrofitBase:setNameAndStrengthAndLv(self.ui.m_lblEquipName, name, strength, level, color)
        suitIdsStr = equipInfo:call('getSuitIdsStr')
        equipId = equipInfo:call('getEquipId')
    else
        self.ui.m_lblStrength:setString('')
        self.ui.m_lblEquipName:setString(getLang(self.m_equipData.name))
        local equipColor = self.m_equipInfo:call('getColor')
        local color = EquipmentController:getEquipShowColor(equipColor)
        self.ui.m_lblEquipName:setColor(color)
    end
    RetrofitBase:createEquipIcon({parent = self.ui.m_nodeEquip, uuid = self.m_equipData.id, width = 100})
    --套装宝石
    local suits = self.retrofitModel:getRetrofitSuits(suitIdsStr, equipId)
    local indexNum = 1
    for i,v in ipairs(suits) do
        self.ui['m_sprSuit'..i]:setVisible(false)
        if v.suitId ~= self.ban_suit then 
            local m_sprSuit = self.ui['m_sprSuit'..indexNum]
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

function EquipRetrofit:updateItems()
    -- 所需道具 4个固定道具 1个可变数量道具 1个装备
    if not self.m_retrofitCells then
        local num = 6
        self.m_retrofitCells = {}
        for i = 1, num do
            local cell = EquipRetrofitCell:create(1)
            self.ui['m_nodeItem'..i]:addChild(cell)
            table.insert(self.m_retrofitCells, cell)
        end
        self.m_retrofitCells[5]:setType(2)
        self.m_retrofitCells[6]:setType(6)
        self.m_retrofitCells[6]:setItemScale(1)
    end
    local can = self:checkRetrofit()
    local items = self.m_retrofitCost.items
    local equips = self.m_retrofitCost.equips
    for i, v in ipairs(items) do
        self.m_retrofitCells[i]:refreshCell(v, i)
        --light
        self.m_retrofitCells[i]:setLight(can)
    end
    self.m_retrofitCells[6]:refreshCell(equips, 6)
    self.m_retrofitCells[6]:setLight(can)
    self:updateRate()

end

function EquipRetrofit:updateRate()
    -- 刷新概率
    local item = self.m_retrofitCost.items[5]
    self.ui.m_lblRate:setVisible(not not item.itemId)
    if item.itemId then
        local nowRate = item.nowRate or 0
        nowRate = string.format('%.2f%%', nowRate)
        self.m_rate = nowRate
        local str = GlobalDataCtr.checkIsGreenServer() and getLang('52802690', nowRate) or getLang('52376329', nowRate)
        self.ui.m_lblRate:setString(str) --52376329=暗影黑曜石数量决定成功率\n当前概率{0}
    end
end

function EquipRetrofit:clearStone()
    -- 清空缓存的信息
	EquipmentController:call("getInstance"):clearCachedStonePutOnData()
end

function EquipRetrofit:checkRetrofit()
    --检查进化的条件
    local items = self.m_retrofitCost.items
    local equips = self.m_retrofitCost.equips
    local material = tostring(items[5].itemId or '')
    for i, v in ipairs( items) do
        if not v.enough then
            return false
        end
    end
    local uuid = equips.eUuid
    if not uuid then
        return false
    end
    return true, uuid, material
end

function EquipRetrofit:onClickPreview()
    -- 预览
    local equips = self.m_retrofitCost.equips
    local from = 2
    local eUuid = equips.eUuid--'ec581c73f2ac447994cfac1932c9a61c'
    if string.isNilOrEmpty(eUuid) then
        --52376289=请先选择要特殊改造的装备，再预览！
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52376289"))
        return
    end
    local equipId = self.m_equipData.id
    local params = {from = from, eUuid = eUuid, equipId = equipId, ban_suit = self.ban_suit}
    local view = Drequire('game.equipment.retrofit.EquipRetrofitResult'):create(params)
    PopupViewController:addPopupView(view)
end

function EquipRetrofit:onClickGet()
    -- 获取
    local items = self.m_retrofitCost.items
    local itemId = items[5].itemId
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
	if view then
		PopupViewController:call("addPopupView", view)
    end
end

function EquipRetrofit:onClickRetrofit() 
    -- 进化
    local can, uuid, material = self:checkRetrofit()
    if not can then
        --E100165=道具数量不足
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100165"))
        return
    end
    local function done()
        local equipId = self.m_equipData.id
        local cmdManager = self.control:getCmdManager()
        cmdManager:reqRetrofit(uuid, equipId, material)
    end

    if CCCommonUtilsForLua:isFunOpenByKey("equipment_retrofit_advance") then
        -- 特殊改造弹出 二次确认面板
        local equips = self.m_retrofitCost.equips
        local from = 2
        local eUuid = equips.eUuid
        local equipId = self.m_equipData.id
        local params = {from = from, eUuid = eUuid, equipId = equipId, ban_suit = self.ban_suit}
        local dialog = Drequire('game.equipment.retrofit.EquipRetrofitDialog'):create(params, done)
        PopupViewController:addPopupView(dialog)
    else
        --52376348=当前成功率为：{0} \n请确认是否进行特殊改造？
        YesNoDialog:show(getLang('52376348', self.m_rate), done)
    end
end

function EquipRetrofit:onClickItem(idx)
    -- 点击item
    if idx == 5 then
        -- 道具
        local items = self.m_retrofitCost.items
        local itemInfo = items[5]
        --[[
        if not itemInfo.enough then
            --E100165=道具数量不足
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100165"))
            return
        end
        local itemId = itemInfo.itemId
        local count, info = Utils.getItemNum(itemId)
        local maxNum = math.min(count, itemInfo.maxNum)
        local NewToolNumSelectView = Drequire("game.CommonPopup.NewToolNumSelectView")
		local view = NewToolNumSelectView:create(itemId, itemInfo.minNum, maxNum, nil, 4 , "221006" , "102137" , nil , Events.EquipRetrofitChangeItemNum , nil)
		PopupViewController:addPopupView(view)
        ]]
        local groupId = math.floor(tonumber(self.m_equipData.id) / 10)
	    local pos = self.ui.m_nodeItem5:convertToWorldSpace(ccp(0, 0))
        Drequire("game.equipment.StoneSelectView")
		local view = StoneSelectView.create(groupId, pos.y, 1, itemInfo.items)
		PopupViewController:call("addPopupView", view)
    elseif idx == 6 then
        -- 装备
        if not self.m_popSelect then
            self.m_popSelect = Drequire('game.equipment.retrofit.EquipRetrofitSelect'):create(6)
            self.ui.m_nodePop:addChild(self.m_popSelect)
        end
        local node = self.ui.m_nodeItem6
        local pos = node:getParent():convertToWorldSpace(ccp(node:getPosition()))
        pos = self.ui.m_nodePop:convertToNodeSpace(pos)
        self.m_popSelect:setPositionY(pos.y)
        local equips = self.m_retrofitCost.equips
        self.m_popSelect:refreshView(equips)
        self.m_popSelect:show()
    end
end

function EquipRetrofit:onClickRules()
    -- 说明
    --681820=说明 52376330=特殊改造分页说明
    local ruleId = GlobalDataCtr.checkIsGreenServer() and "52802691" or "52376330"
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(ruleId),{title = getLang("681820")})
	PopupViewController:addPopupView(view)
end

function EquipRetrofit:onSelectItem(eUuid)
    -- 选中装备
    if self.m_popSelect then
        self.m_popSelect:hide()
    end
    local equips = self.m_retrofitCost.equips
    equips.eUuid = eUuid
    self.m_retrofitCells[6]:refreshCell(equips, 6)
    self:updateView()
end

function EquipRetrofit:onSelectStoneItem()
    -- 选中道具
    local groupId = math.floor(tonumber(self.m_equipData.id) / 10)
	local stoneId = EquipmentController:call("getInstance"):getPutOnStoneByEquipGroupId(groupId)
    local itemData = self.m_retrofitCost.items[5]
    if stoneId ~= 0 then
        itemData.itemId = stoneId
    else
        itemData.itemId = nil
    end
    self.m_retrofitCells[5]:refreshCell(itemData, 5)
    self:updateRate()
end

function EquipRetrofit:onChangeItemNum(data)
    -- 改变道具的数量
    local paperData = dictToLuaTable(data)
	local itemId = paperData.id
	local num = paperData.num
    local items = self.m_retrofitCost.items
    local itemInfo = items[5]
    if itemId ~= itemInfo.itemId then
        return
    end
    itemInfo.selNum = num
    self.m_retrofitCells[5]:refreshCell(itemInfo, 5)
    self:updateRate()
end

function EquipRetrofit:onRetrofit(tbl)
    local from = tonumber(tbl.success)
    if from == 1 then 
        local items = self.m_retrofitCost.items
        for i, v in ipairs(items) do
            if v.rewardType == RewardTypeConfig.R_SILVER then
                local costResNum = v.maxNum or 0
                local count = CCCommonUtilsForLua:call("getCurResourceByType", v.rewardType)
                local afterResNum = count - costResNum
                local dict = CCDictionary:create()
                dict:setObject(CCString:create(tostring(afterResNum)), "silver")
                local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
                resourceInfo:call("setResourceData", dict)
                break
            end
        end
    end
    --特殊改造完成
    self.m_retrofitCost = self.retrofitModel:getRetrofitCost(self.m_equipData.id) --所需道具
    self:updateView()

    --result
    if from == 1 then
        local eUuid = tbl.equip.uuid
        local equipId = self.m_equipData.id
        local params = {from = from, eUuid = eUuid, equipId = equipId, ban_suit = self.ban_suit}
        local view = Drequire('game.equipment.retrofit.EquipRetrofitResult'):create(params)
        PopupViewController:addPopupView(view)
    else
        -- 失败
        --52376324=特殊改造失败！原装备已退回。
        YesNoDialog:show(getLang('52376324'))
    end
    self:clearStone()
end

function EquipRetrofit:onToolChange()
    -- 道具数量改变
    self:updateItems()
end

function EquipRetrofit:onEnter()
    -- body
    self:call("showCloseBtn", true)
    self:setTitleName(_lang("52376250"))  --52376250=特殊改造
    
    gNotifierCenter:listen(Events.EquipRetrofitClickItem, self.onClickItem, self)
    gNotifierCenter:listen(Events.EquipRetrofitSelectItem, self.onSelectItem, self)
    registerScriptObserver(self, self.onChangeItemNum, Events.EquipRetrofitChangeItemNum)
    gNotifierCenter:listen(Events.EquipRetrofitOnRetrofit, self.onRetrofit, self)
    registerScriptObserver(self, self.onSelectStoneItem, "msg_suit_stone_put_on")
	registerScriptObserver(self, self.onSelectStoneItem, "msg_suit_stone_take_off")
    registerScriptObserver(self, self.onToolChange, MSG_TOOL_CHANGE)

    self:updateView()
end

function EquipRetrofit:onExit()
    if self.m_popSelect then
        self.m_popSelect:show()
    end
    gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, Events.EquipRetrofitChangeItemNum)
    unregisterScriptObserver(self, "msg_suit_stone_put_on")
	unregisterScriptObserver(self, "msg_suit_stone_take_off")
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
    self:clearStone()
end

------------EquipRetrofitCell--------------
function EquipRetrofitCell:create(tpe)
    -- cell
    local cell = EquipRetrofitCell.new()
    CCBLoadFile('EquipRetrofitCell', cell)
    cell:initCell(tpe)
    return cell
end

function EquipRetrofitCell:initCell(tpe)
    self.m_tpe = tpe -- 1道具不可变 2道具可变 6装备
end

function EquipRetrofitCell:setType(tpe)
    self.m_tpe = tpe
end

function EquipRetrofitCell:setItemScale(scale)
    -- 设置缩放
    self.m_nodeRoot:setScale(scale)
end

function EquipRetrofitCell:setLight(show)
    -- 特效
    self.m_lightItem:setVisible(show)
end

function EquipRetrofitCell:refreshCell(info, idx)
    -- refresh
    self.m_info = info
    self.m_idx = idx --位置
    self.m_btnAdd:setEnabled(self.m_tpe == 2 or self.m_tpe == 6)
    self.m_btnGet:setVisible(false)
    
    if idx<=4 then
        self.m_nodeAdd:setVisible(false)
        self.m_nodeWear:setVisible(true)
        self.m_nodeName:setVisible(true)
        self:createItem()
    elseif idx == 5 then
        -- 可选道具
        self.m_sprBg:setSpriteFrame(CCLoadSprite:call("loadResource", 'GoldenGift_NPBg.png'))
        local haveItem = self.m_info.itemId ~= nil
        self.m_nodeAdd:setVisible(true)
        self.m_nodeWear:setVisible(haveItem)
        self.m_nodeName:setVisible(haveItem)
        self:createItem()
    elseif idx == 6 then
        -- 可选装备
        local haveEquip = self.m_info.eUuid ~= nil
        self.m_nodeAdd:setVisible(true)
        self.m_nodeWear:setVisible(haveEquip)
        self.m_nodeName:setVisible(haveEquip)

        if haveEquip then
            self:createEquip()
        end
    end 
end

function EquipRetrofitCell:createItem()
    local itemId = self.m_info.itemId
    if self.m_tpe == 2 and not itemId then
        self.m_info.enough = false
        return
    end
    local maxNum = self.m_info.maxNum
    local count = 0
    local width = 80
    local rewardType = self.m_info.rewardType
    self.m_nodeIcon:removeAllChildren()
    if rewardType == RewardTypeConfig.R_GOODS then
        local _count, info = Utils.getItemNum(itemId)
        count = _count
        -- CCCommonUtilsForLua:createGoodsIcon(itemId, self.m_nodeIcon, cc.size(width, width))
        local itemData = {type = 0, itemId = itemId}
        LibaoCommonFunc.createItemInfoShow(itemData, self.m_nodeIcon, width, nil, nil, nil, true)
        self.m_nodeIcon:removeChildByTag(GOODS_BG_TAG)
        local need = math.min(count, maxNum)
        self.m_info.selNum = need -- 当前选择的数量
    else
        -- 钢
        count = CCCommonUtilsForLua:call("getCurResourceByType", rewardType)
        local resIconPath = CCCommonUtilsForLua:call("getResourceIconByType", rewardType)
        local resIcon = CCLoadSprite:call("createSprite", tostring(resIconPath))
        CCCommonUtilsForLua:setSpriteMaxSize(resIcon, width, true)
        self.m_nodeIcon:addChild(resIcon)
    end
    local need = math.min(count, maxNum)
    self.m_info.selNum = need -- 当前选择的数量
    self.m_info.enough = false -- 当前是否满足
    self.m_info.enough = self.m_info.selNum>=self.m_info.maxNum
    if self.m_tpe == 2 then
        local _, info = Utils.getItemNum(itemId)
        self.m_info.nowRate = tonumber(info:getProperty('para4'))
    end
    self.m_btnGet:setVisible(not self.m_info.enough)
    self.m_lblNum:setString(table.concat({CC_ITOA_2K(self.m_info.selNum), '/', CC_CMDITOA(self.m_info.maxNum)}, ''))
    local color = cc.WHITE
    if not self.m_info.enough then
        color = cc.RED
    end
    self.m_lblNum:setColor(color)
end

function EquipRetrofitCell:createEquip()
     RetrofitBase:createEquipIcon({parent = self.m_nodeIcon, width = 90, uuid = self.m_info.eUuid})
     RetrofitBase:setNameAndStrengthAndLvByUuid(self.m_lblNum, self.m_info.eUuid)
end

function EquipRetrofitCell:onClickAdd()
    gNotifierCenter:trigger(Events.EquipRetrofitClickItem, self.m_idx)
end

function EquipRetrofitCell:onClickGet()
    -- 获取
    local rewardType = self.m_info.rewardType
    if rewardType == RewardTypeConfig.R_GOODS then
        local itemId = self.m_info.itemId
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
        if view then
            PopupViewController:call("addPopupView", view)
        end
    else
        local view = require("game.CommonPopup.UseResToolView"):create(rewardType)
        PopupViewController:addPopupInView(view)
    end
end

return EquipRetrofit