local KnightActInfoPanel = class("KnightActInfoPanel",PopupBaseView)

function KnightActInfoPanel:ctor( )
    utils.getExtendClass( "Template_ui" ):create(self,"KnightActInfoPanel.ccbi",0,nil,true,{"onClickOpen","onClickBtnClose"})
    self:initNode()
end

function KnightActInfoPanel:initNode( )
    self.mainCtl = require("game.knightActivity.KnightActivityController"):getInstance()
    local levelCtl = require("game.knightActivity.knightLevel.KnightActLevelController"):getInstance()
    local icon,name = levelCtl:getRankIconAndName()
    local subLevel = levelCtl:getRankSubLevel()
    local text = getLang(name) .."+"..subLevel
    self.ui.m_labelTitle:setString(getLang("681882"))
    self.ui.m_tipsLbl:setString(getLang("681883",text))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_openBtn, getLang("681886"))
end

function KnightActInfoPanel:onClickOpen(  )
    PopupViewController:call("removeAllPopupView")
    self.mainCtl:openMainView()
end

function KnightActInfoPanel:onClickBtnClose( )
    self:call("closeSelf")
end

return KnightActInfoPanel