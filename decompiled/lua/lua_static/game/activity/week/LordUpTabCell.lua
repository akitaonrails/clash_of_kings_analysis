--[[
	领主提升页签单元格
	2018.6.4	Awen
]]

local LordUpTabCell = class("LordUpTabCell", 
	function ( )
		return cc.TableViewCell:create()
	end
)
LordUpTabCell.__index = LordUpTabCell

function LordUpTabCell.create( idx,name,uitype )
    local view = LordUpTabCell.new()
    Drequire("game.activity.week.LordUpTabCell_ui"):create(view, 1)
    view:initView( idx,name,uitype )
    return view
end

function LordUpTabCell:initView( idx,name,uitype )
    self.v_idx = idx
    self.v_uitype = uitype
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab, getLang(name))
    return true
end

function LordUpTabCell:onClickTab(  )
    CCSafeNotificationCenter:call("postNotification", "LordUpTabCell.refresh", CCInteger:create(self.v_idx))
    Dprint('LordUpTabCell:onClickTab',self.v_uitype)
    if self.v_uitype and self.v_uitype=='LordUpView' then
        CCSafeNotificationCenter:call("postNotification", "LordUpView.changeTabWithData", CCInteger:create(self.v_idx))
    else
	   CCSafeNotificationCenter:call("postNotification", "LordUpRankView.changeTabWithData", CCInteger:create(self.v_idx))
    end
end

function LordUpTabCell:refresh( data )
    local _index = tolua.cast(data,"CCInteger"):getValue()
    Dprint('LordUpTabCell:refresh', _index)
    self.ui.m_tab:setEnabled(_index ~= self.v_idx)
end

function LordUpTabCell:onEnter()
	Dprint('LordUpTabCell:onEnter')
    
    registerScriptObserver(self, self.refresh, 'LordUpTabCell.refresh')
end

function LordUpTabCell:onExit()
    unregisterScriptObserver(self, 'LordUpTabCell.refresh')
end

return LordUpTabCell