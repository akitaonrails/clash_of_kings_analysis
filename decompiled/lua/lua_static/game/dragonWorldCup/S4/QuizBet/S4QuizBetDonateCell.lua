-- 世界杯S4 竞猜 物资捐献Cell
local S4QuizBetDonateCell = class("S4QuizBetDonateCell", cc.TableViewCell)

function S4QuizBetDonateCell:create()
    local cell = S4QuizBetDonateCell.new()
    Drequire("game.dragonWorldCup.S4.QuizBet.S4QuizBetDonateCell_ui"):create(cell, 0)
    return cell
end

function S4QuizBetDonateCell:refreshCell(info, idx)
    self.dwcs4QBCtrl = require("game.dragonWorldCup.S4.QuizBet.S4QuizBetController").getInstance()
    self.m_curNum = 0
    self.m_maxNum = math.min(atoi(info.max), self.dwcs4QBCtrl:getDBS8ItemNum(info.id))
    self.info = info
    self.idx = idx
    self.ui.m_numMaxText:setString("/" .. info.max)
    if info.rate and tonumber(info.rate) > 0.0 then
        self.ui.m_lblDes1:setString(getLang("10200697", info.rate))
    else
        self.ui.m_lblDes1:setString("")
    end 

    self.ui.m_nodeIcon:removeAllChildren()
	local itemData = {}
	itemData.type = 0
	itemData.itemId = info.id
	itemData.num = self.dwcs4QBCtrl:getDBS8ItemNum(info.id)
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_nodeIcon, 75, nil, self.ui.m_lblItemNum, nil, true)
    
    self.m_controlSlider = self.dwcs4QBCtrl:initSliderBar(self.ui.m_barNode, 0, self.m_maxNum, self.m_editBox)
    self.m_editBox = self.dwcs4QBCtrl:initEditBox(self.ui.m_editNode, 1, self.m_controlSlider)

    local function valueChanged (pSender)
        if nil == pSender then
            return
        end           
        local pControl = pSender
        local changedInt = math.ceil(pControl:getValue())
        self.m_curNum = changedInt
        self.m_editBox:setText(tostring(changedInt))
        if info.fn then
            info.fn(info.id, changedInt)
        end
    end
    self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256)
end

function S4QuizBetDonateCell:onAddClick()
    if self.m_curNum < self.m_maxNum then
        self.m_curNum = self.m_curNum + 1
        self.m_editBox:setText(tostring(self.m_curNum))
        self.m_controlSlider:setValue(self.m_curNum)
    end
end

function S4QuizBetDonateCell:onSubClick()
	if self.m_curNum > 0 then
        self.m_curNum = self.m_curNum - 1
        self.m_editBox:setText(tostring(self.m_curNum))
        self.m_controlSlider:setValue(self.m_curNum)
    end
end

return S4QuizBetDonateCell