-- @Author:fenghaibin 
-- @Date: 2022-12-15
-- @Description: 五龙送福活动 商店view

local FiveDragonsBlessingExchange = class("FiveDragonsBlessingExchange", PopupBaseView)

local ALL_NUM = 5
function FiveDragonsBlessingExchange:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"FiveDragonsBlessingExchange.ccbi",0,nil,true,
    {"onClickGet"})
	self:initView()
    self:registerTouchFuncs()
end

function FiveDragonsBlessingExchange:initView()
    self.ui.m_numTxt:setString(getLang('52512542',0))
    self.ui.m_titleTxt:setString(getLang('52512541'))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang('52512543'))
    self.ui.m_btnGet:setEnabled(false)
    self:refreshView()
	return true
end

function FiveDragonsBlessingExchange:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.FiveDragonsBlessing.FiveDragonsBlessingMgr").getInstance()
    end
    return self.m_mgrIns
end

function FiveDragonsBlessingExchange:onEnter()
    UIComponent:call("showPopupView", 1)
end

function FiveDragonsBlessingExchange:onExit()

end

function FiveDragonsBlessingExchange:refreshView()
    local exchangeData = self:getMgrIns():getCurDataMem('exchangeConfigs')
    self.m_exchangeData = exchangeData
    self.m_data = self.m_data or {}
    if not table.isNilOrEmpty(exchangeData) then
        self.m_inputNumber = {}
        for idx = 1, ALL_NUM do
            local card_id = exchangeData[idx].itemId
            local cnt = atoi(utils.getItemNum(card_id))
            local inputNumber = utils.getExtendClass( 'inputNumber',true ):create({0,cnt},nil, 0)
            self.ui.m_barRoot:addChild(inputNumber)
            inputNumber:setScale(0.8)
            inputNumber:setPosition(ccp(50, 300 - 100 * idx))
            inputNumber.m_editNode:setPositionX(200)
            inputNumber.m_numNode:setPositionX(20)
            inputNumber:getNumberChangeEvent():add(self.onNumberChange,self)
            table.insert(self.m_inputNumber, inputNumber)
        end
    end
end

function FiveDragonsBlessingExchange:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBg, x, y) then
        self.touchType = 1
    end
    return true
end

function FiveDragonsBlessingExchange:onTouchMoved(x, y)
end

function FiveDragonsBlessingExchange:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBg, x, y)==false then
        self:closeSelf()
    end
end

function FiveDragonsBlessingExchange:onCloseButtonClick()
    self:closeSelf()
end

function FiveDragonsBlessingExchange:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function FiveDragonsBlessingExchange:onNumberChange()
    local score = 0
    for idx = 1, ALL_NUM do
        local rwd_num = self.m_exchangeData and self.m_exchangeData[idx] and self.m_exchangeData[idx].rewardNum
        score = score + self.m_inputNumber[idx]:getNumber() * atoi(rwd_num)
    end
    self.ui.m_btnGet:setEnabled(score > 0)
    self.m_curSelectScore = score
    self.ui.m_numTxt:setString(getLang('52512542',score))
end

function FiveDragonsBlessingExchange:onClickGet(pSender)
    if utils.delayClickBtn( pSender, 1.5 ) or table.isNilOrEmpty(self.m_exchangeData) then
        return
    end
    if self.m_curSelectScore and self.m_curSelectScore > 0 then
        local reqStr = ''
        for idx = 1, ALL_NUM do
            local card_id = self.m_exchangeData[idx].itemId
            local num = self.m_inputNumber[idx]:getNumber()
            if num > 0 then
                if idx == 1 then
                    reqStr = string.join('',reqStr,card_id,';',num)
                else
                    reqStr = string.join('',reqStr,'|',card_id,';',num)
                end
            end
        end
        if not string.isNilOrEmpty(reqStr) then
            local function confirmFunc()
                self:getMgrIns():reqExchangeItem(reqStr)
                self:closeSelf()
            end
            YesNoDialog:show(getLang("52512544"), confirmFunc)
        end
    end
end

return FiveDragonsBlessingExchange