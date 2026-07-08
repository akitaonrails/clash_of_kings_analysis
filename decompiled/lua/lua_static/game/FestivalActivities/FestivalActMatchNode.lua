---凯旋巡礼界面
local FestivalActMatchNode = class("FestivalActMatchNode", cc.Layer)
function FestivalActMatchNode:ctor(actId, ccb_ui)
    CCLoadSprite:call("loadDynamicResourceByName","FestivalMatch_face")
	ccb_ui = ccb_ui or "game.FestivalActivities.FestivalActMatchNode_ui"
	Drequire(ccb_ui):create(self, 0)
	self.controller = require("game.FestivalActivities.FestivalActMatchCtr").getInstance()
	self.actId = actId
 
end

function FestivalActMatchNode:create(actId, ccb_ui)
	local node = FestivalActMatchNode.new(actId, ccb_ui)
	if node:initNode() then return node end

end

function FestivalActMatchNode:initNode( )
    self.helpDialog = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "help")
    --self.ui.m_btnHelp:setVisible(self.helpDialog ~= "")
    self.libaoIndex = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para3")
  
    self:initBuffs()
    self.controller:reqData(self.actId)

	return true
end
function FestivalActMatchNode:initBuffs()
    local para1 =  CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
    --para1 ="41576280;50;1|41576280;50;1|41576280;50;1"
    local temp =  string.split(para1,"|")
    self.buffs = {}
    for i, v in ipairs(temp) do
       local buff = string.split(v,";")
       local data = {dialogId = buff[1] or "",percent = buff[3] or "0", num = buff[2] or 0}
       table.insert(self.buffs,data)
    end
end
function FestivalActMatchNode:refreshUI()
   local actData = self.controller:getData(self.actId)
   if not actData then return end

   --进度
    ---创建进度

    for i=1,2 do
         self.ui["m_nodeProgress"..i] :setVisible(actData.scoreData[i] ~= nil)
        if actData.scoreData[i] then
            local progressBarSize = self.ui["m_progressNode"..i]:getContentSize()
            local viewWidth = progressBarSize.width - 60
           
           self["progressView"..i] =
                createACommonProgressView(
                actData.scoreData[i].award,
                actData.scoreData[i].pro,
                function(one)
                   self.controller:reqReward(self.actId,actData.scoreData[i].type == 1 ,one.target,one.index)
                end,
                viewWidth
            )
            if  self["progressView"..i] then
                self.ui["m_progressNode"..i]:removeAllChildren()
                self["progressView"..i]:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height * 0.35))
                self.ui["m_progressNode"..i]:addChild(self["progressView"..i])
            end
        end
    end
 
end
function FestivalActMatchNode:paySuccess(ref)
    local id = ref and ref:getCString()
    if not id  then return end
    if id == self.libaoIndex then
       self.controller:reqData(self.actId)
    end
        
end
function FestivalActMatchNode:onClickBtnBuff(  )
    local festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
    local startTime, endTime = festivalCtl:getActivityStartAndEndTime(self.actId)
 
    local data = {endTime = endTime,buffs =  self.buffs,title = "671407"}
    local view = Drequire('game.FestivalActivities.FestivalActMatchTip'):create(data)
    PopupViewController:addPopupView(view)
end

function  FestivalActMatchNode:onClickBtnLibao()
    CCCommonUtilsForLua.jumpToTarget(115,tonumber(self.libaoIndex == "" and 1 or self.libaoIndex))
end
function FestivalActMatchNode:onEnter( )
    registerScriptObserver(self, self.refreshUI, "MSG_FESTIVAL_ACTIVITIES_DATA") 
    registerScriptObserver(self, self.paySuccess, PAYMENT_COMMAND_RETURN)
end

function FestivalActMatchNode:onExit( )
	unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end




return FestivalActMatchNode