
local FactionKingdomCooperationView = class('FactionKingdomCooperationView', cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

local NUM_CELLS = 5
local CELL_WIDTH = 120
local CELL_HEIGHT = 150
function FactionKingdomCooperationView:create(dataInfo, viewSize)
    local view = FactionKingdomCooperationView.new(viewSize)
    if view:initView(dataInfo) then
        return view
    end
end

function FactionKingdomCooperationView:ctor(viewSize)
    utils.getExtendClass( "Template_ui" ):create(self,"FactionKingdomCooperationView.ccbi", 0, viewSize,true,nil)
end

function FactionKingdomCooperationView:initView(dataInfo)
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
 
    local state =  self.m_ctrl:getFactionState()
    
    
    if state == FACTION_STATE.MATCHING_STATE then 

        self.ui.CooperationText:setString(getLang("52248257"))
    elseif  state == FACTION_STATE.ANNOUNCING_STATE then 
        self.ui.CooperationText:setString(getLang("52248258"))
    end 
    return true
end

function FactionKingdomCooperationView:onEnter( ... )
end

function FactionKingdomCooperationView:onExit( ... )
end

function FactionKingdomCooperationView:onCleanup()
	
end



return FactionKingdomCooperationView