
local FactionKingdomEndingView = class('FactionKingdomEndingView', cc.Layer)

function FactionKingdomEndingView:create(dataInfo, viewSize)
    local view = FactionKingdomEndingView.new(viewSize)
	
    if view:initView(dataInfo) then
        return view
    end
end

function FactionKingdomEndingView:ctor(viewSize)
    utils.getExtendClass( "Template_ui" ):create(self,"FactionKingdomEndingView.ccbi", 0, viewSize,true,{
		}
	)
end

function FactionKingdomEndingView:initView(dataInfo)
    self.ui.m_titleLbl:setString(getLang("672004"))
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    -- 计算高度用
    self.msgEventCell = Drequire("game.NewWorld.kingdomInfo.FactionKingdomWaringEventCell"):create(1)
    self:addChild(self.msgEventCell)
    self.msgEventCell:setVisible(false)
    self.m_data = dataInfo
    self:initTableViewByOwner()
    self:showMsgList()
    return true
end

function FactionKingdomEndingView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_msgListNode", 
    "game.NewWorld.kingdomInfo.FactionKingdomWaringEventCell", 
    1, 5, "FactionKingdomWaringEventCell")
end

function FactionKingdomEndingView:showMsgList()
    self.m_msgList = self.m_ctrl:getMsgList(self.m_data.newsArr)
    self.ui:setTableViewDataSource("m_msgListNode", self.m_msgList)
end

function FactionKingdomEndingView:cellSizeForTable(tab, idx)
    local info = self.m_msgList[idx + 1]
    local height = self.msgEventCell:getCellHeight(info)
    return 640, height
end

function FactionKingdomEndingView:onEnter( ... )
end

function FactionKingdomEndingView:onExit( ... )
end

function FactionKingdomEndingView:onCleanup()
end


return FactionKingdomEndingView