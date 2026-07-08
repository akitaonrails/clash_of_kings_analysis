--兄弟会 战友招募 盟友召集主界面
local FestivalActivitiesRecruitmentMain = class('FestivalActivitiesRecruitmentMain', PopupBaseView)

local FestivalAcRecruitmentCtl = require("game.FestivalActivities.FestivalActivitiesRecruitmentController").getInstance()


function FestivalActivitiesRecruitmentMain:create()
    local view = FestivalActivitiesRecruitmentMain.new()
    utils.getExtendClass( "Template_ui" ):create(view,"FestivalActivitiesRecruitmentMain.ccbi",0,nil,true,{"onClickClose"})
    if view:initView() then
        return view
    end
end

function FestivalActivitiesRecruitmentMain:initView()
    self.uiLayer= {}
    self.mainConfig = FestivalAcRecruitmentCtl:getRecruitConfig()
    self.mainConfig[1].isSelect = true
    local FestivalActBtnView = Drequire("game.FestivalActivities.FestivalActBtnView")
    FestivalActBtnView:createBtnTB(self.ui.nodeBtnList,self.mainConfig,function(info)
        self:refreshNode(info)
    end)
    self:refreshNode(self.mainConfig[1])
    return true
end
function FestivalActivitiesRecruitmentMain:refreshNode(info)
     if not self.uiLayer[info.actId] then
        local layer = Drequire(info.path):create(info.actId)
        self.ui.m_listNode:addChild( layer)
        self.uiLayer[info.actId] = layer
     end
     for i,v in ipairs(self.mainConfig) do
         if  self.uiLayer[v.actId] then
             self.uiLayer[v.actId]:setVisible(info.actId == v.actId)
         end
     end
end

function FestivalActivitiesRecruitmentMain:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function FestivalActivitiesRecruitmentMain:onEnter() 
end

function FestivalActivitiesRecruitmentMain:onExit()
end

return FestivalActivitiesRecruitmentMain
