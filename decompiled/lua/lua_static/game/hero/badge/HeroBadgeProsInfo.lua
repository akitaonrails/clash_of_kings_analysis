-- @Author: yanwei
-- @Date: 2021-05-07 17:49:22
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-07 17:49:22
-- 单条属性描述
local HeroBadgeProsInfo = class('HeroBadgeProsInfo', PopupBaseView)
local HeroBadgeProsInfoCell = class('HeroBadgeProsInfoCell', CCTableViewCell)
local Utils = Drequire('game.formationTrain.utils.Utils')

function HeroBadgeProsInfo:create(proInfo)
    local view = HeroBadgeProsInfo.new()
    utils.getExtendClass( "Template_ui" ):create(view,"HeroBadgeProsInfo.ccbi",0,nil,true,
        {})
    if view:initView(proInfo) then
        return view
    end
end

function HeroBadgeProsInfo:initView(proInfo)
    registerTouchHandler(self)
    self.m_proInfo = proInfo
    self.control = HeroBadgeController:getInstance()
    self.configModel = self.control:getConfigModel()
    self.m_proList = {}
    if proInfo.active then
        local config = proInfo.config
        self.m_proList = self.configModel:getRandomByTypeColorStar(config.type, config.color, config.star)
    else
        local baseConfig = proInfo.baseConfig
        self.m_proList = self.configModel:getRandomByTypeColorStar(baseConfig.type, baseConfig.color, proInfo.star)
    end

    self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList, owner = self})
    self.m_tableView:reloadData()

    self.ui.m_desName:setString(getLang('5600234'))
    return true
end

function HeroBadgeProsInfo:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_desbg, x, y) then
        self:call("closeSelf")
    end
    return true
end

function HeroBadgeProsInfo:onTouchMoved(x, y)

end

function HeroBadgeProsInfo:onTouchEnded(x, y)

end

function HeroBadgeProsInfo:cellSizeForTable(tab, idx)
    return 350, 30
end

function HeroBadgeProsInfo:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = HeroBadgeProsInfoCell:create()
    end
    cell:refreshCell(self.m_proList[idx+1], idx)
    return cell
end

function HeroBadgeProsInfo:numberOfCellsInTableView()
    return #self.m_proList
end

function HeroBadgeProsInfo:onEnter()
    self:call('setModelLayerOpacity', 0)
end


-----------------------HeroBadgeProsInfoCell---------------------
function HeroBadgeProsInfoCell:create()
    local cell = HeroBadgeProsInfoCell.new()
    CCBLoadFile('HeroBadgeProsInfoCell', cell)
    cell:initView()
    return cell
end

function HeroBadgeProsInfoCell:initView()
    self.control = HeroBadgeController:getInstance()
end

function HeroBadgeProsInfoCell:getEffectStr(_effect, _value, _format)
    -- 作用号的组合
    _effect = _effect or ''
    _format = _format or '%.2f'
    if not string.isNilOrEmpty(_effect) then
        _effect = string.split(_effect, ';')[1]
    end
    local format1 = CCCommonUtilsForLua:call("getEffPM", _effect)
    if format1 == '+' then
        format1 = '' -- 单独处理，加号不显示
    end
    local format2 = CCCommonUtilsForLua:call("getEffFormat", _effect)
    return string.format("%s".._format.."%s", format1, _value, format2)
end

function HeroBadgeProsInfoCell:refreshCell(info, idx)
    -- 刷新
    self.m_info = info
    self.m_lblName:setString(getLang(info.effect_name))
    local min = self:getEffectStr(info.effect, info.value_min)
    local max = self:getEffectStr(info.effect, info.value_max)
    self.m_lblRate:setString(string.format("%s~%s", min, max))
    if info.color == "5" then
        local str = string.format("%s(max%s)",min,max)
        local tempLb = cc.Label:createWithSystemFont(str, "Helvetica", 18)
        local width = tempLb:getContentSize().width
        self.m_lblName:setArea(cc.rect(0,0,320-width,30))
        self.m_lblRate:setArea(cc.rect(0,0,width,30))
        self.m_lblRate:setString(str)
        self.m_lblRate:setFontSize(18)
    end
    
end

return HeroBadgeProsInfo