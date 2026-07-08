local KnightTeamInviteTitleCell = class("KnightTeamInviteTitleCell",function ( ) 
	return CCTableViewCell:new()
end)
local PlayerCell = Drequire("game.knightActivity.teamBattle.KnightTeamInvitePlayerCell")
local playerHeight = 95

function KnightTeamInviteTitleCell:create( )
    local cell = KnightTeamInviteTitleCell.new()
    utils.getExtendClass( "Template_ui" ):create(cell,"KnightTeamInviteTitleCell.ccbi",0,nil,true,{"onClickFlodBtn"})
    return cell
end

function KnightTeamInviteTitleCell:refreshCell(info,idx)
    self.select = info.select
    self.parent = info.parent
    self.m_data = info.data
    self.index = idx + 1
    self.ui.m_titleLabel:setString(info.title)
    self:setFlodState()
end

function KnightTeamInviteTitleCell:setFlodState( )
    local function createPlayerNode( )
        self.ui.m_listNode:removeAllChildren()
        local height = 0
        for k,v in ipairs(self.m_data) do
            local playerNode = PlayerCell:create(v)
            playerNode:setPosition(ccp(0,height))
            height  = height - playerHeight
            self.ui.m_listNode:addChild(playerNode)
        end
    end
    if not self.select then
        self.ui.m_titleNode:setPositionY(0)
        self.ui.m_listNode:setPositionY(0)
        self.ui.m_arrowSpr:setRotation(0)
        self.ui.m_listNode:setVisible(false)
    else
        self.ui.m_listNode:setVisible(true)
        self.ui.m_arrowSpr:setRotation(90)
        self.ui.m_titleNode:setPositionY(#self.m_data * playerHeight)
        self.ui.m_listNode:setPositionY(#self.m_data * playerHeight)
        createPlayerNode()
    end
end

function KnightTeamInviteTitleCell:onClickFlodBtn( )
    self.parent:onClickFlod(self.index)
end

return KnightTeamInviteTitleCell