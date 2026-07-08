--厉兵秣马活动 界面
local TroopsTranningDonateView = class("TroopsTranningDonateView", PopupBaseView)

function TroopsTranningDonateView:create()
    local view = TroopsTranningDonateView.new()
  
    Drequire("game.troopsTranningRank.TroopsTranningDonateView_ui"):create(view, 0)
    if view:initView() then return view end
end

function TroopsTranningDonateView:ctor()
    self.ctrl = require("game.troopsTranningRank.TroopsTranningRankController").getInstance()
    self.alldonateItems = {}
    self.donateItems = {}
end

function TroopsTranningDonateView:initView()
    local i = 0
    for k,v in pairs(self.ctrl.donateItemConfig) do
        i = i +1
        local index = math.floor((i- 1) / 5) + 1
        if not self.alldonateItems[index] then
            self.alldonateItems[index] = {}
        end
        
        table.insert(self.alldonateItems[index],k)
    end
    self:refreshUI()
    return true
end
function TroopsTranningDonateView:getScore(  )
    local score = 0
    if not table.isNilOrEmpty(self.donateItems) then
        for i,v in ipairs(self.donateItems) do
            score = score + self.ctrl.donateItemConfig[v.itemId]*v.num
        end
    end
    return score
end
function TroopsTranningDonateView:refreshUI()
   self.ui.m_btnDonate:setEnabled(getTimeStamp() < self.ctrl.addScoreEndTime)
     self.ui.m_lbScore:setString(getLang("52145717",self:getScore()))
     self.ui:setTableViewDataSource("m_donateTV",self.donateItems)

     self.ui:setTableViewDataSource("m_ItemTV",self.alldonateItems)
     self.ui.m_lbMyDonate:setString(getLang("52145716",self.ctrl.donateScore))
end
function TroopsTranningDonateView:onClickDonate()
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
function TroopsTranningDonateView:onClickCancel()
    self.donateItems = {}
    self.ui:setTableViewDataSource("m_donateTV",self.donateItems)
    self.ui.m_lbScore:setString(getLang("52145717",0))
   
end
function TroopsTranningDonateView:selectDonateItemCallBack(ref)
    if not ref then return end
    local data =  dictToLuaTable(ref)
    local item = {type = 0,quiz = 1,itemId = data.itemId,num = data.num}
    local isHave = false
    for i,v in ipairs(self.donateItems) do
        if v.itemId == data.itemId then
            v.num = v.num + data.num
            isHave = true
            break
        end
    end
    if isHave ==  false then
        table.insert(self.donateItems,item)
    end
    self.ui.m_lbScore:setString(getLang("52145717",self:getScore()))
    self.ui:setTableViewDataSource("m_donateTV",self.donateItems)
end
function TroopsTranningDonateView:onEnter(  )
    self:setTitleName(getLang("250016"))
    registerScriptObserver(self, self.selectDonateItemCallBack, "TroopsTranningDonate_select")
    registerScriptObserver(self, self.refreshUI, "TroopsTranning_refresh")
end
function TroopsTranningDonateView:onExit(  )
    unregisterScriptObserver(self, "TroopsTranning_refresh")
    unregisterScriptObserver(self, "TroopsTranningDonate_select")
end
function TroopsTranningDonateView:onClickInfo()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52145719"))
    PopupViewController:addPopupView(view)
end

return TroopsTranningDonateView
