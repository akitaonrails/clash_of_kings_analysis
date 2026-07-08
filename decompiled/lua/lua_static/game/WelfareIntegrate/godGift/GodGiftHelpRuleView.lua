local GodGiftHelpRuleView = class("GodGiftHelpRuleView", PopupBaseView)

function GodGiftHelpRuleView.create(actId,data)
	local view = GodGiftHelpRuleView.new(actId)
	Drequire("game.CommonPopup.RankActComponent.RankActDetailView_ui"):create(view, 0)
	if view:initView(data)  then return view end
end

function GodGiftHelpRuleView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_secTableView", "game.WelfareIntegrate.godGift.GodGiftHelpRuleCell", 1, 5, "RankActInfoCell")
end

function GodGiftHelpRuleView:initView(data)
   
    local title = data and data.title and data.title  or "681023"
    local desc =  data and data.desc  and  data.desc or "681024"
    local actId = data and data.actId and data.actId or ""
    local xmlName = data and data.xmlName and data.xmlName or "god_blessing_invite"
    self.ui.m_labelTitle:setString(getLang(title))
    self.ui.m_descTitle:setString(getLang(desc))

    local _xmlData = CCCommonUtilsForLua:getGroupByKey(xmlName)
    local sourceData = {}
    for _, data in ipairs4ScatteredT(_xmlData) do
        if actId == "" or (actId ~= "" and data.actId and actId == data.actId) then
              table.insert(sourceData, data)
        end
       
    end
    self.ui:setTableViewDataSource("m_secTableView", sourceData)

    registerTouchHandler(self)
    self:setTouchEnabled(true)

	return true
end

function GodGiftHelpRuleView:onClickBtnClose(  )
	PopupViewController:call("removePopupView", self)
end

function GodGiftHelpRuleView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x ,y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function GodGiftHelpRuleView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    PopupViewController:call("removePopupView", self)
end

return GodGiftHelpRuleView
