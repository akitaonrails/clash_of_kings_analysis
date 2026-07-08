--@Description: 战斗记录界面
--@Author: HanXiaoQiang
--@Date: 2019-12-26 20:26:31
--@LastEditTime: 2019-12-26 20:26:43
--@LastEditors: HanXiaoQiang

local CiviMiracleDefenceReportView = class("CiviMiracleDefenceReportView",PopupBaseView)

function CiviMiracleDefenceReportView:create( ... )
    local view = CiviMiracleDefenceReportView.new()
    Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceReportView_ui"):create(view)
    if view:initView() then
        return view
    end
end

function CiviMiracleDefenceReportView:initView()
    self.ctl = DataController.CiviMiracleDefenceController
    self.ui.m_scoreTxt:setString(getLang("10300010",self.ctl:getPersonalScore()))
    self.ctl:sendReqServerCmd(CiviMiracleConstData.MESSAGE_TYPE[4])
    return true
end

function CiviMiracleDefenceReportView:onEnter()
    -- self:setTitleName(getLang("115203"))
    registerScriptObserver(self,self.refreshView,CiviMiracleConstData.refreshReportView)
    registerScriptObserver(self,self.openBattleReport,CiviMiracleConstData.openMail)
end

function CiviMiracleDefenceReportView:onExit( )
    unregisterScriptObserver(self,CiviMiracleConstData.refreshReportView)
    unregisterScriptObserver(self,CiviMiracleConstData.openMail)
end

function CiviMiracleDefenceReportView:refreshView(dict)
    local data = dictToLuaTable(dict)
    -- dump(data,"hxq CiviMiracleDefenceReportView:refreshView data is")
    if data.history then
        self.ui:setTableViewDataSource("m_tableView",data.history)
    end
end

function CiviMiracleDefenceReportView:openBattleReport(param)
	if param then
		local result = param:objectForKey("result")
		result = tolua.cast(result, "CCArray")
		if result then
			local count = result:count()
			if count > 0 then
				local info = result:objectAtIndex(0)
				MailController:call("getInstance"):call("openMailByData", info, false)
			else
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("115282"))
			end
		end
	end
end

return CiviMiracleDefenceReportView

