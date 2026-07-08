-- @Author:fenghaibin 
-- @Date: 2022-12-15
-- @Description: 五龙送福活动 主页面 cell

local FiveDragonsBlessingCell = class("FiveDragonsBlessingCell", cc.TableViewCell)

function FiveDragonsBlessingCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"FiveDragonsBlessingCell.ccbi",0,nil,true,
    {'onClickGo'})
end

function FiveDragonsBlessingCell:refreshCell( info, idx )
    self.m_info = info
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_goBtn, getLang('52512538'))
    self.ui.m_pLabelDes:setString(getLang(info.task_name))
end

function FiveDragonsBlessingCell:onClickGo()
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(self.m_info.task_go_type,self.m_info.task_go)
end

return FiveDragonsBlessingCell