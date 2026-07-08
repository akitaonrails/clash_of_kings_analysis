-- 巨龙S10 指挥界面cell
local DragonBattleNewObCommandDataCell = class("DragonBattleNewObCommandDataCell",
    function()
        return cc.Layer:create()
    end
)

DragonBattleNewObCommandDataCell.__index = DragonBattleNewObCommandDataCell

local colorType = {
    white=cc.c3b(249,243,227),
    gray=cc.c3b(147,147,147),
    green=cc.c3b(124,230,87),
}
local NumType = {
    int = 1, --整数
    percentage = 2, --百分比
    unit = 3, --单位
}

function DragonBattleNewObCommandDataCell:create()
    local ret = DragonBattleNewObCommandDataCell.new()
	Drequire("game.dragonBattle.S10.command.DragonBattleCommandDataCell_ui"):create(ret)
	if ret:initView() then
		return ret
    end
    return nil
end

function DragonBattleNewObCommandDataCell:initView()
    self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
    return true
end

function DragonBattleNewObCommandDataCell:refreshCell(data, idx)
    self.data = data
    self.ui.m_node1:setVisible(data.cellType == 1)
    self.ui.m_node2:setVisible(data.cellType == 2)
    self.ui.m_node3:setVisible(data.cellType == 3 or data.cellType == 4 or data.cellType == 5)
    self.ui.m_lblDes3_1:setPositionX(100)
    self.ui.m_lblDes3_2:setString("")
    if data.cellType == 1 then
        self:refreshNode1(data)
    elseif data.cellType == 2 then
        self.ui.m_lblDes1_1:setString(data.name)
        self.ui.m_lblDes1_2:setString(CC_ITOA_K(atoi(data.killNum)))
        self.ui.m_signSpr:setSpriteFrame(self.dbs10Ctrl:getCommandTeamBgById(data.teamIndex))
    elseif data.cellType == 3 then
        self.ui.m_lblDes3_1:setPositionX(60)
        self.ui.m_lblDes3_1:setString(self:getBuildName(data))
        self.ui.m_lblDes3_2:setString(CC_ITOA_K(atoi(data.killNum)))
        self.ui.m_lblDes3_3:setString(CC_ITOA_K(atoi(data.deadNum)))
        self.ui.m_lblPos:setString(self:getPointByIndex(data.point))
        local posX = self.ui.m_lblDes3_1:getContentSize().width/2 + 10 + self.ui.m_lblDes3_1:getPositionX()
        self.ui.m_btnPos:setPositionX(posX)
        self.ui.m_lblPos:setPositionX(posX)
    elseif data.cellType == 4 then
        self.ui.m_lblDes3_1:setString(self:getBuildName(data))
        self.ui.m_lblPos:setString(self:getPointByIndex(data.point))
        self.ui.m_lblDes3_3:setString(CC_ITOA_K(atoi(data.attWinNum)))
        local posX = self.ui.m_lblDes3_1:getContentSize().width/2 + 10 + self.ui.m_lblDes3_1:getPositionX()
        self.ui.m_btnPos:setPositionX(posX)
        self.ui.m_lblPos:setPositionX(posX)
    elseif data.cellType == 5 then
        self.ui.m_lblDes3_1:setString(self:getBuildName(data))
        self.ui.m_lblPos:setString(self:getPointByIndex(data.point))
        self.ui.m_lblDes3_3:setString(CC_ITOA_K(atoi(data.defWinNum)))
        local posX = self.ui.m_lblDes3_1:getContentSize().width/2 + 10 + self.ui.m_lblDes3_1:getPositionX()
        self.ui.m_btnPos:setPositionX(posX)
        self.ui.m_lblPos:setPositionX(posX)
    end
end

function DragonBattleNewObCommandDataCell:getBuildName(data)
    local name = self.dbs10Ctrl:getBuildNameByType(data.buildId)
    if atoi(data.pointType) == WorldCityType.DB_TERRITORIAL_WAR_CARRIAGE_POINT then
        name = data.carriageType == "-2" and getLang("53139890") or getLang("53139889")
    end
	return name
end

function DragonBattleNewObCommandDataCell:onClickPos(pSender, event)
    if atoi(self.data.pointType) == WorldCityType.DB_TERRITORIAL_WAR_CARRIAGE_POINT then
        return
    end
	local point = WorldController:call("getPointByIndex", atoi(self.data.point))
    if SceneController:call("getCurrentSceneId") == 11 then
        PopupViewController:call("removeAllPopupView")
        WorldMapView:call("gotoTilePoint", point)
    end
end

function DragonBattleNewObCommandDataCell:getPointByIndex(index)
    local point = WorldController:call('getPointByIndex', atoi(index))
    local str = string.format("(x:%s,y:%s)", point.x, point.y)
    if atoi(self.data.pointType) == WorldCityType.DB_TERRITORIAL_WAR_CARRIAGE_POINT then
       str = "(x:-,y:-)"
    end
	return str
end

function DragonBattleNewObCommandDataCell:refreshNode1(data)
    self.ui.m_titleLabel:setString(getLang(data.name))
	local fontWidth = self.ui.m_titleLabel:getContentSize().width
	self.ui.m_titleBg:setScaleX(fontWidth / 176 + 0.4)

	local num1 = atoi(data.num[1])
	local num2 = atoi(data.num[2])

	local max = num1 > num2 and num1 or num2

	if data.type == NumType.int then
		self.ui.m_num1:setString(CC_CMDITOA(num1))
		self.ui.m_num2:setString(CC_CMDITOA(num2))
	elseif data.type == NumType.percentage then
		self.ui.m_num1:setString(string.format("%.1f", num1 * 100) .. "%")
		self.ui.m_num2:setString(string.format("%.1f", num2 * 100) .. "%")
	elseif data.type == NumType.unit then
		self.ui.m_num1:setString(CC_ITOA_K(num1))
		self.ui.m_num2:setString(CC_ITOA_K(num2))
	else
		self.ui.m_num1:setString(CC_CMDITOA(num1))
		self.ui.m_num2:setString(CC_CMDITOA(num2))
	end

	if num1 == max and num2 ~= max then
		self.ui.m_num1:setColor(cc.c3b(69, 194, 225))
		self.ui.m_num2:setColor(cc.c3b(222, 52, 35))
	elseif num1 ~= max and num2 == max then
		self.ui.m_num1:setColor(cc.c3b(222, 52, 35))
		self.ui.m_num2:setColor(cc.c3b(69, 194, 225))
	else
		self.ui.m_num1:setColor(cc.c3b(222, 52, 35))
		self.ui.m_num2:setColor(cc.c3b(69, 194, 225))
	end

	local pro1 = 0
	local pro2 = 0
	
	if max > 0 then
		pro1 = num1 / max
		pro2 = num2 / max
	end

    local scaleAc1 = cc.ScaleTo:create(1, pro1, 1)
    local scaleAc2 = cc.ScaleTo:create(1, pro2, 1)
    self.ui.m_pro1:stopAllActions()
    self.ui.m_pro2:stopAllActions()
    self.ui.m_pro1:runAction(scaleAc1)
    self.ui.m_pro2:runAction(scaleAc2)
end

function DragonBattleNewObCommandDataCell:onEnter()
  
end

function DragonBattleNewObCommandDataCell:onExit()
    
end

return DragonBattleNewObCommandDataCell
