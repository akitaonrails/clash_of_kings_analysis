--漫游东大路活动 通用物品捐献界面
local EastRoadCommonDonate = class("EastRoadCommonDonate", PopupBaseView)

function EastRoadCommonDonate:create()
    local view = EastRoadCommonDonate.new()
  
    Drequire("game.EastRoad.EastRoadCommonDonate_ui"):create(view, 0)
    if view:initView() then return view end
end

function EastRoadCommonDonate:ctor()
    self.ctrl =  require("game.EastRoad.EastRoadCtl"):getInstance()
    self.alldonateItems = {}
    self.donateItems = {}
    self.ctrl.itemTypes = {18,19,20}
end

function EastRoadCommonDonate:initView()
   
    local j = 0
    for i,type in ipairs (self.ctrl.itemTypes) do 
        local data = ToolController:call("getToolIdsByType", tonumber(type))
        local arr = arrayToLuaTable(data)
        for k,v in pairs (arr) do 
            j = j +1
            local index = math.floor((j - 1) / 4) + 1
            if not self.alldonateItems[index] then
                self.alldonateItems[index] = {}
            end
            table.insert(self.alldonateItems[index],v)
        end
       
    end

    self:refreshUI()
    return true
end
function EastRoadCommonDonate:getScore(  )
    local score = 0
    if not table.isNilOrEmpty(self.donateItems) then
        for i,v in ipairs(self.donateItems) do
            score = score + (self.ctrl.commonDonateScore or 1) *v.num
        end
    end
    return score
end
function EastRoadCommonDonate:refreshUI()
     self.ui.m_btnDonate:setEnabled(true)
     self.ui:setTableViewDataSource("m_donateTV",self.donateItems)
     self.ui:setTableViewDataSource("m_ItemTV",self.alldonateItems)
    
end
function EastRoadCommonDonate:onClickDonateBtn()
    local data = { title = "52045287",descText = getLang("52045270",self:getScore()),btnCallBack = function ()
        self:reqDonate()
    end,btn2Name ="52045288",btnName = "52052011"}
    local view = Drequire("game.FestivalActivities.SixAnniversary.FestivalActPuzzleRewardTip"):create(data,"EastRoadCommonDonateConfirm.ccbi")
    PopupViewController:call("addPopupView", view)
end
function EastRoadCommonDonate:reqDonate()
    local donatestr = ""
    for i,v in ipairs(  self.donateItems) do
        donatestr = table.concat( {donatestr,v.itemId,";",v.num} )
        if i < #self.donateItems then
           donatestr= donatestr.. "|"
        end
    end
    if donatestr ~= "" then
       self.ui.m_btnDonate:setEnabled(false)
       self.ctrl:reqDonate(donatestr)
       self.donateItems = {}
    end
end

function EastRoadCommonDonate:selectDonateItemCallBack(ref)
    if not ref then return end
    local itemId = ref:getCString()
    local num = getToolCount(itemId)
    table.insert(self.donateItems,{itemId = itemId,num = num})
end
function EastRoadCommonDonate:onEnter(  )
    self:setTitleName(getLang("52045284"))
    registerScriptObserver(self, self.selectDonateItemCallBack, "EastRoadCommonDonate_select")
    registerScriptObserver(self, self.refreshUI, "EastRoad_refresh")
end
function EastRoadCommonDonate:onExit(  )
    unregisterScriptObserver(self, "EastRoad_refresh")
    unregisterScriptObserver(self, "EastRoadCommonDonate_select")
end
function EastRoadCommonDonate:onClickInfo()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52145719"))
    PopupViewController:addPopupView(view)
end

return EastRoadCommonDonate
