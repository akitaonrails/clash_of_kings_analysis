--周年倒计时 导航汇总界面
local SevenYearCountDownActPage = class("SevenYearCountDownActPage", function( )
	  return PopupBaseView:create()
end)

function  SevenYearCountDownActPage:ctor()
   self.ctrl = require("game.SevenYearCountDown.SevenYearCountDownCtl").getInstance()
end

function SevenYearCountDownActPage:create()
	local view = SevenYearCountDownActPage.new()
	CCLoadSprite:call("loadDynamicResourceByName", "SevenYearCountDown_face")
	Drequire("game.SevenYearCountDown.SevenYearCountDownActPage_ui"):create(view, 0)
    if view:initNode() then return view end
end

function SevenYearCountDownActPage:initNode( )
	self.ctrl:reqData()
    return true
end
function SevenYearCountDownActPage:refreshUI()
	 self.ui:setTableViewDataSource("m_listTableView",self.ctrl.unLockActId)
end
function SevenYearCountDownActPage:tableCellTouched(tab, cell)
    if cell and self.ctrl.activityEnd <= getTimeStamp() then
       --解锁倒计时结束
	   local idx = cell:getIdx() + 1
	   local actId = self.ctrl.unLockActId[idx]
	   local jump = self.ctrl.actDataXml[actId].jump
	   --jump = "110,57555"
	   if jump then
		  local temp = string.split(jump,",")
		  CCCommonUtilsForLua.jumpToTarget(temp[1],temp[2])
	   else
		  ActivityController.getInstance():openActUI(actId)
	   end
	  
    end
end
function SevenYearCountDownActPage:onEnter( )
	self:setTitleName(getLang("690150"))
	registerScriptObserver(self, self.refreshUI, "SevenYearCountDown_refresh")
end
function SevenYearCountDownActPage:onExit( )
    unregisterScriptObserver(self, "SevenYearCountDown_refresh")
end
return SevenYearCountDownActPage