local MonthCardPropertyView = class("DressIntroductionRewardView", PopupBaseView)

function MonthCardPropertyView:create(pType, lv)
    local view = MonthCardPropertyView.new(pType, lv)
    Drequire("game.WelfareIntegrate.monthCard.MonthCardPropertyView_ui"):create(view)
    view:initView()
    return view
end

function MonthCardPropertyView:ctor(pType, lv)
    self.pType = pType
    self.lv = lv
end

function MonthCardPropertyView:initView(params)
    dump(params,"MonthCardPropertyView:initView+++")
    self.ui.m_titleLabel:setString(getLang("102271"))       --102271=详情

    if self.pType == 1 then
        self.ui.m_titleLabel1:setString(getLang("350116"))     --350116=特权等级     
        self.ui.m_titleLabel2:setString(getLang("350117"))     --350117=属性加成     
    else
        self.ui.m_titleLabel1:setString(getLang("350116"))     --350116=特权等级 
        self.ui.m_titleLabel2:setString(getLang("350120"))     --350120=额外领取
    end

    self.sourceData = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("monthlypack_level")
    for k, v in ipairs4ScatteredT(xmlData) do
        if atoi(v.type) == self.pType then
            v.curLv = self.lv
            table.insert(self.sourceData, v)
        end
    end

    self.ui:setTableViewDataSource("m_listTableView", self.sourceData)
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    return true
end

function MonthCardPropertyView:cellSizeForTable(table,index)
    return 520, 60
end

function MonthCardPropertyView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function MonthCardPropertyView:onEnter()

end

function MonthCardPropertyView:onExit()

end

function MonthCardPropertyView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function MonthCardPropertyView:onTouchMoved(x, y)
    self.touchedInView = false
end

function MonthCardPropertyView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        self:onCloseButtonClick()
    end
end

return MonthCardPropertyView

