
local FactionKingdomSelectAvatarView = class('FactionKingdomSelectAvatarView', function ( ... )
	return PopupBaseView:create()
end)

function FactionKingdomSelectAvatarView:create(dataInfo, viewSize)
    local view = FactionKingdomSelectAvatarView.new(viewSize)
    if view:initView(dataInfo) then
        return view
    end
end

function FactionKingdomSelectAvatarView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"FactionKingdomSelectAvatarView.ccbi", 0, nil,true,{
		"onClickCloseBtn", "onClickConfirm", }
	)

end

function FactionKingdomSelectAvatarView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_infoList", 
    "game.NewWorld.kingdomInfo.FactionKingdomSelectAvatarCell", 1, 2, "FactionKingdomSelectAvatarCell")
end

function FactionKingdomSelectAvatarView:initView(dataInfo)
    registerTouchHandler(self)
    self:initTableViewByOwner()

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnConfirm, getLang('190055'))
    self.ui.m_titleName:setString(getLang("52248026"))
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    local info = self.m_ctrl:getFactionKingdomInfoData()

    self.curIndex = tonumber(info.kingdomInfo.avatar)
    self.kingAvatarIndex = self.curIndex
    local curTbl = {}
    for i = 1, 5 do
        curTbl[i] = {
            index = i,
            beSelect = i == self.curIndex
        }
    end

    self.ui.m_btnConfirm:setEnabled(false)
    self.m_cellList = curTbl
    self.ui:setTableViewDataSource("m_infoList", self.m_cellList)
    
    return true
end

function FactionKingdomSelectAvatarView:onEnter( ... )
end

function FactionKingdomSelectAvatarView:onExit( ... )
end

function FactionKingdomSelectAvatarView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_bgNode, x, y) then
        self.touchType = 1
    end
    return true
end

function FactionKingdomSelectAvatarView:onTouchMoved(x, y)

end

function FactionKingdomSelectAvatarView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_bgNode, x, y)==false then
        PopupViewController:call("removeLastPopupView")
    end
end

function FactionKingdomSelectAvatarView:onClickCloseBtn( ... )
    self:call("closeSelf")
end

function FactionKingdomSelectAvatarView:onClickConfirm( ... )
    if self.curIndex ~= self.kingAvatarIndex then
        self.m_ctrl:reqChangeKingdomAvatar(self.curIndex)
        self:call("closeSelf")
    end
end

function FactionKingdomSelectAvatarView:tableCellTouched(tab, cell)
    if cell then
        if cell.m_info.beSelect then
            return
        end
        local oldCell = tab:cellAtIndex(self.curIndex-1)
        if oldCell then
            oldCell:setSelect(false)
            cell.m_info.beSelect = false
        end
        self.curIndex = cell.m_info.index
        cell.m_info.beSelect = true
        cell:setSelect(true)

        self.ui.m_btnConfirm:setEnabled(self.curIndex ~= self.kingAvatarIndex)
    end
end

return FactionKingdomSelectAvatarView