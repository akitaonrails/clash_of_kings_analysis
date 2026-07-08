-- @Author: yanwei
-- @Date: 2022-01-11 10:44:54
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-01-11 10:44:54
-- 额外属性改造
local EquipRetrofitAttribute = class('EquipRetrofitAttribute', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local EquipRetrofitAttributeCell = class('EquipRetrofitAttributeCell', cc.TableViewCell)

function EquipRetrofitAttribute:create(eUuid)
    local view = EquipRetrofitAttribute.new()
    Drequire("game.equipment.retrofit.attribute.EquipRetrofitAttribute_ui"):create(view, 1)
    if view:initView(eUuid) then
        return view
    end
end

function EquipRetrofitAttribute:initView(eUuid)
    self.m_eUuid = eUuid -- 装备uuid
    self.control = EquipRetrofitController:getInstance()
    self.retrofitModel = self.control:getRetrofitModel()
    self.configModel = self.control:getConfigModel()
    self.m_tabIdx = 1
    self.m_dataList = {}
    self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList, owner = self})
    self:updateView()
    return true
end

function EquipRetrofitAttribute:updateView()
    self.m_eInfo = EquipmentController:call("getMyEquipInfoByUuid", self.m_eUuid)
    self.m_equipId = self.m_eInfo:call('getEquipId')
    local retrofitAttrStr = self.m_eInfo:call('getRetrofitAttrStr')
    self.m_selectEffectId = nil -- 当前已选择的作用号Id
    -- 额外改造属性信息
    self.m_attributes = self.retrofitModel:getRetrofitAttributes(retrofitAttrStr, self.m_equipId )
    self:refreshTab()

    self:refreshTop()
    self:refreshBottom()
end

function EquipRetrofitAttribute:refreshTab()
    for index = 1, 2 do
        self.ui['m_btnTab'..index]:setEnabled(index ~= self.m_tabIdx)
        local isShowTabRpt = self.control:checkRetrofitAttributeRed(self.m_eInfo, index)
        self.ui['m_tabRedPt'..index]:setVisible(isShowTabRpt)
    end
end

function EquipRetrofitAttribute:refreshTop()
    -- 头部升级信息
    local attribute = self.m_attributes[self.m_tabIdx]
    local sel = attribute.effectId ~= '0'
    -- self.ui.m_lblNone:setVisible(not sel)
    self.ui.m_nodeInfos:setVisible(true)
    local maxLv = attribute.maxLv
    self.ui.m_lblValue1:setString('Lv.'..attribute.lv)
    self.m_selectEffectId = attribute.effectId
    if sel then
        local desc = getLang(attribute.effectCfg.desc)
        desc = desc..DataController.LuaEffectController:getEffectFormatStr(attribute.effectCfg.effect, attribute.value)
        self.ui.m_lblValue2:setString(desc)
        if attribute.nextValue then
            desc = getLang(attribute.effectCfg.desc)
            desc = desc..DataController.LuaEffectController:getEffectFormatStr(attribute.effectCfg.effect, attribute.nextValue)
            self.ui.m_lblValue3:setString(desc)
        else
            -- 671749=已达到最大等级
            self.ui.m_lblValue3:setString(getLang('671749'))
        end
    else
        -- 52376265=未选择属性！请选择心仪的属性
        self.ui.m_lblValue2:setString(getLang('52376265'))
        self.ui.m_lblValue3:setString(getLang('52376265'))
    end
    local need_item = attribute.levelCfg.need_item
    need_item = string.split(need_item, ';')
    local itemId = need_item[1]
    self.m_itemId = itemId
    local needNum = tonumber(need_item[2])
    self.ui.m_nodeIcon:removeAllChildren()
    CCCommonUtilsForLua:createGoodsIcon(itemId, self.ui.m_nodeIcon, cc.size(50, 50))
    self.ui.m_nodeIcon:removeChildByTag(GOODS_BG_TAG)
    local userNum = Utils.getItemNum(itemId)
    local numStr = CC_ITOA_K(userNum)..'/'..CC_CMDITOA(needNum)
    self.ui.m_itemNum:setString(numStr)
    local color = cc.WHITE
    if userNum<needNum then
        color = cc.RED
    end
    self.ui.m_itemNum:setColor(color)
    self.ui.m_btnUp:setEnabled(attribute.lv<maxLv)
end

function EquipRetrofitAttribute:refreshBottom()
    -- 底部可选列表
    local attribute = self.m_attributes[self.m_tabIdx]
    local equipId = self.m_eInfo:call('getEquipId')
    self.m_dataList = self.retrofitModel:getRetrofitAttributeList(attribute.lv, attribute.id, equipId)
    Utils.reloadData(self.m_tableView)

    local isShowlblAttr = CCCommonUtilsForLua:isFunOpenByKey("equipment_retrofit_advance")    
    if self:checkIsAttributeOne() then
        isShowlblAttr = false
    end
    self.ui.m_lblAttributeNum:setVisible(isShowlblAttr)
    local equipCfg = self.configModel:getEquipDataById(self.m_equipId)
    local attributeNum = self.m_eInfo:call('getRFTAttrNum')
    local maxNum = tonumber(equipCfg.attribute_change or 0)
    self.ui.m_lblAttributeNum:setString( getLang('52045631', math.max(0, maxNum-attributeNum)))
end

function EquipRetrofitAttribute:checkIsAttributeOne()
    local attributeOne = false
    if GlobalDataCtr.checkIsGreenServer() and CCCommonUtilsForLua:isFunOpenByKey("attribute_one") and #self.m_dataList<=1 then
        attributeOne = true
    end
    return attributeOne
end

function EquipRetrofitAttribute:cellSizeForTable(tab, idx)
    return 640, 60
end
function EquipRetrofitAttribute:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = EquipRetrofitAttributeCell:create()
    end
    cell:refreshCell(self.m_dataList[idx+1], idx, self.m_selectEffectId)
    return cell
end
function EquipRetrofitAttribute:numberOfCellsInTableView(tab, idx)
    return #self.m_dataList
end

function EquipRetrofitAttribute:onClickPros1()
    self.m_tabIdx = 1
    self:updateView()
end

function EquipRetrofitAttribute:onClickPros2()
    self.m_tabIdx = 2
    self:updateView()
end

function EquipRetrofitAttribute:onClickGet()
    -- 获取
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_itemId)
	if view then
		PopupViewController:call("addPopupView", view)
    end
end

function EquipRetrofitAttribute:onClickUp()
    -- 升级一次
    local attribute = self.m_attributes[self.m_tabIdx]
    local maxLv = attribute.maxLv
    if attribute.lv>=maxLv then
        return
    end
    local no_sel = attribute.effectId == '0'
    if no_sel then
        -- 52376346=请先选择想要的属性类型
        YesNoDialog:show(getLang('52376346'))
        return
    end
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqUpgradeAttribute(self.m_eUuid, self.m_tabIdx-1)
end

function EquipRetrofitAttribute:onClickRules()
    -- 说明
    --681820=说明 52376331=额外属性分页说明
    local ruleId = GlobalDataCtr.checkIsGreenServer() and "52802688" or "52376331"
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(ruleId),{title = getLang("681820")})
	PopupViewController:addPopupView(view)
end

function EquipRetrofitAttribute:onSelectAttribute(effectId)
    -- 点击更换属性
    -- 次数
    local equipCfg = self.configModel:getEquipDataById(self.m_equipId)
    local attribute_change = tonumber(equipCfg.attribute_change or 0)
    local attributeNum = self.m_eInfo:call('getRFTAttrNum')
    if attributeNum>=attribute_change then
        -- 52045096=今日次数已用完！
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52045096"))
        return
    end
    -- 判断金币
    local costCount = tonumber(equipCfg.attribute_change_gold or 0)
    local goldCount = GlobalData:call("getPlayerInfo"):getProperty("gold")
    local fix = CCCommonUtilsForLua:call("getEffectValueByNum", 6249)
    if  fix > 0 then
        local baseValue = costCount
        local checkValue = math.max(0, baseValue * (1 - fix/100))
        costCount = math.floor(checkValue)
    end
    if goldCount<costCount then
        YesNoDialog:call("gotoPayTips")
        return
    end
    local function clickyes()
        local cmdManager = self.control:getCmdManager()
        cmdManager:reqAttributeChange(self.m_eUuid, effectId, self.m_tabIdx-1)
    end
    --52376278=更换属性需要消耗金币，属性值受槽位等级的影响
    local str = self:checkIsAttributeOne() and getLang("52802689") or getLang("52376278")
    local btnNameStr = self:checkIsAttributeOne() and getLang("101274") or getLang("221267")
    local dialog = YesNoDialog:call("showButtonAndGold", str, cc.CallFunc:create(clickyes), btnNameStr, costCount)
end

function EquipRetrofitAttribute:onUpgradeAttribute()
    self:updateView()
end

function EquipRetrofitAttribute:onAttributeChange()
    self:updateView()
end

function EquipRetrofitAttribute:onEnter()
    gNotifierCenter:listen(Events.EquipRetrofitSelectAttribute, self.onSelectAttribute, self)
    gNotifierCenter:listen(Events.EquipRetrofitOnAttributeChange, self.onAttributeChange, self)
    gNotifierCenter:listen(Events.EquipRetrofitOnUpgradeAttribute, self.onUpgradeAttribute, self)
end

function EquipRetrofitAttribute:onExit()
    gNotifierCenter:ignoreScope(self)
end

-------------EquipRetrofitAttributeCell------------

function EquipRetrofitAttributeCell:create()
    local cell = EquipRetrofitAttributeCell.new()
    CCBLoadFile('EquipRetrofitAttributeCell', cell)
    cell:initCell()
    return cell
end

function EquipRetrofitAttributeCell:initCell()
    -- body
end

function EquipRetrofitAttributeCell:refreshCell(info, idx, selId)
    self.m_info = info
    self.m_idx = idx
    self.m_selId = selId

    local effectCfg = info.effectCfg
    local nowValue = info.nowValue
    local maxValue = info.maxValue
    self.m_lblDes1:setString(getLang(effectCfg.desc))
    local desc = {DataController.LuaEffectController:getEffectFormatStr(effectCfg.effect, nowValue), '(max', DataController.LuaEffectController:getEffectFormatStr(effectCfg.effect, maxValue), ')'}
    self.m_lblValue1:setString(table.concat(desc, ''))

    self:setBtnEnabled(selId ~= effectCfg.id)

    local equipment_retrofit_advance = CCCommonUtilsForLua:isFunOpenByKey("equipment_retrofit_advance")
    self.m_btnChange:setVisible( not equipment_retrofit_advance )
    self.m_btnChangeNew:setVisible( equipment_retrofit_advance )
end

function EquipRetrofitAttributeCell:setBtnEnabled(enable)
    local equipment_retrofit_advance = CCCommonUtilsForLua:isFunOpenByKey("equipment_retrofit_advance")
    if equipment_retrofit_advance then
        self.m_btnChangeNew:setEnabled(enable)
        local btnChangeNewStr = enable and getLang(164823) or getLang(5530085)
        if GlobalDataCtr.checkIsGreenServer() and self.m_info.attributeCount<=1 and enable then
            btnChangeNewStr = getLang(101731)
        end
        CCCommonUtilsForLua:setButtonTitle( self.m_btnChangeNew, btnChangeNewStr)
    else
        CCCommonUtilsForLua:setSpriteGray(self.m_sprChange, not enable)
        self.m_btnChange:setEnabled(enable)
    end
end

function EquipRetrofitAttributeCell:onClickChange()
    gNotifierCenter:trigger(Events.EquipRetrofitSelectAttribute, self.m_info.effectCfg.id)
end

return EquipRetrofitAttribute