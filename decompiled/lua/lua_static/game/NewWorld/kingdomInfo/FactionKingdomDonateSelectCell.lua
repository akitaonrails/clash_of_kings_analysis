local FactionKingdomDonateSelectCell = class("FactionKingdomDonateSelectCell", function()
    return cc.Layer:create()
end)

function FactionKingdomDonateSelectCell:ctor()
    utils.getExtendClass("Template_ui"):create(self,"FactionKingdomDonateSelectCell.ccbi",0,nil,true)
end

function FactionKingdomDonateSelectCell:refreshCell(info , idx)
    self.m_info = info
    self:setData(info.soldierId)
end

function FactionKingdomDonateSelectCell:onEnter()
end

function FactionKingdomDonateSelectCell:onExit()
end

function FactionKingdomDonateSelectCell:setData(soldierId)
    if string.isNilOrEmpty(soldierId) then
        return
    end

    self.m_soldierId = soldierId

    local name = CCCommonUtilsForLua:call("getNameById", self.m_soldierId)
    local picName = ArmyController:call("getInstance"):call("getArmyIconById", self.m_soldierId)
    self.m_cntNum = TroopsController:call("getInstance"):getProperty("m_tmpConfSoldiers")[self.m_soldierId] or 0
    self.ui.m_nameLabel:setString(name)

    self.ui.m_picNode:removeAllChildren()
    self.m_iconPath = picName
    local star = ArmyController:call("getInstance"):call("getStarlvById", self.m_soldierId)
    local pic = SoldierIconCell:call("create", picName, 110, self.m_soldierId, true, star)

    self.ui.m_picNode:addChild(pic)
    pic:setPositionY(-10)

    self.ui.m_levelNode:removeAllChildren()
    local num1 = CCCommonUtilsForLua:getPropByIdGroup("arms", self.m_soldierId, "level")
    local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num1))
    self.ui.m_levelNode:addChild(pic1)
    
    -- 显示当前兵种图标
	local armType = CCCommonUtilsForLua:call("getPropByIdGroup","arms", soldierId,"arm")
	local armPic = string.format("Icon_army_type%s.png", armType)
	local _iconFrame =  CCLoadSprite:call("getSF", armPic)
	if _iconFrame then
		self.ui.m_armyTypeIcon:setVisible(true)
		self.ui.m_armyTypeIcon:setSpriteFrame(_iconFrame)
	end

    self.ui.m_barRoot:removeAllChildren()
    local num = 0
    local battleInfos = TroopsController:call("getInstance"):getProperty("m_tmpBattleInfos")
    if battleInfos[self.m_soldierId] ~= nil then
        num = battleInfos[self.m_soldierId]
    end

    local params = {
        progImg = "bg_xuetiao_2.png",
        bgImg = "bg_xuetiao_di_1.png",
        thumbImg = "icon_03_1.png",
        editImage = "bg_di_02_1.png",
        addImg = "icon_02_1.png",
        subImg = "icon_01_1.png",
        editSize = cc.size(110,30),
    }
    local inputNumber = utils.getExtendClass( 'inputNumber',true ):create({0,self.m_cntNum}, nil, num, params)
    inputNumber:setPosition(ccp(50, 0))
    inputNumber.m_editNode:setPositionX(160)
    inputNumber.m_numNode:setPositionX(20)
    inputNumber:getNumberChangeEvent():add(self.onNumberChange,self)
    inputNumber.m_addSpr:setScale(1)
    inputNumber.m_subSpr:setScale(1)
    inputNumber.m_sprBg:setVisible(false)
    inputNumber.m_editBox:setFontColor(cc.c3b(255,228,138))
    self.ui.m_barRoot:addChild(inputNumber)
    self.m_inputNumber = inputNumber
end

function FactionKingdomDonateSelectCell:onNumberChange()
    TroopsController:call("getInstance"):call("updateTmpBattleData", self.m_soldierId, self.m_inputNumber:getNumber(), self.m_soldierId, false)
    if self.m_info and self.m_info.parentView then
        self.m_info.parentView:refreshDonateNum()
    end
end

return FactionKingdomDonateSelectCell