-- 远征捐献界面
local ExpeditionDonateView = class( "ExpeditionDonateView", 
	function() return PopupBaseView:create() end)

function ExpeditionDonateView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "fortress_face")
	local view = ExpeditionDonateView.new()
	Drequire("game.fortress.donate.ExpeditionDonateView_ui"):create(view, 1)
	view:initView()
	return view
end

function ExpeditionDonateView:ctor()
    self.ctrl = require("game.fortress.donate.ExpeditionDonateController").getInstance()
    self.alldonateItems = {}
    self.donateItems = {}
end

function ExpeditionDonateView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_buffTv", "game.fortress.donate.ExpeditionDonateBuffCell", 1, 5, "ExpeditionDonateBuffCell")
	TableViewSmoker:createView(self.ui, "m_ItemTV", "game.fortress.donate.ExpeditionDonateCell", 1, 3, "TroopsTranningDonateCell")
	TableViewSmoker:createView(self.ui, "m_donateTV", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function ExpeditionDonateView:onClickRank()
	local view = Drequire('game.fortress.donate.ExpeditionDonateRankView'):create()
    PopupViewController:addPopupInView(view)
end

function ExpeditionDonateView:initView()
    self.ctrl:getDonateItemConfig()
    self.ctrl:reqInfo()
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

function ExpeditionDonateView:getScore(  )
    local score = 0
    if not table.isNilOrEmpty(self.donateItems) then
        for i,v in ipairs(self.donateItems) do
            score = score + self.ctrl.donateItemConfig[v.itemId]*v.num
        end
    end
    return score
end

function ExpeditionDonateView:refreshUI()
    -- self.ui.m_btnDonate:setEnabled(getTimeStamp() < self.ctrl.addScoreEndTime)
    self.ui.m_lbScore:setString(getLang("52145717",self:getScore()))
    self.ui:setTableViewDataSource("m_donateTV",self.donateItems)

    self.ui:setTableViewDataSource("m_ItemTV",self.alldonateItems)
    self.ui.m_lbMyDonate:setString(getLang("52145716", CC_ITOA_K(self.ctrl.donationScore)))
    local data = {}
    for k, v in ipairs(self.ctrl.donateBuffConfig) do
        if atoi(v.stage) == FortressController.getInstance():getCurStage() 
        and atoi(v.level) ~=0 then
            table.insert(data, v)
        end
    end
    self.ui:setTableViewDataSource("m_buffTv", data)

    self.ui.m_buffTv:reloadData()

    self.ui.m_lblPoints1:setString(string.format("%s:%s",  getLang("386002"), CC_ITOA_K(self.ctrl.sumScore))) 
    
    local nextScore = CCCommonUtilsForLua:call("getParamByGroupAndKey", "newexped_donation", "level", tostring(self.ctrl.level+1), "maxScore")
    self.ui.m_lblPoints2:setString(string.format("%s:%s",  getLang("386003"), CC_ITOA_K(atoi(nextScore)))) 
    self.ui.m_btnDonate:setEnabled(true)
end

function ExpeditionDonateView:onClickDonate()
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

function ExpeditionDonateView:onClickCancel()
    self.donateItems = {}
    self.ui:setTableViewDataSource("m_donateTV",self.donateItems)
    self.ui.m_lbScore:setString(getLang("52145717",0))
end

function ExpeditionDonateView:selectDonateItemCallBack(ref)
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
function ExpeditionDonateView:onEnter(  )
    self:setTitleName(getLang("250016"))
    registerScriptObserver(self, self.selectDonateItemCallBack, "ExpeditionDonate_select")
    registerScriptObserver(self, self.refreshUI, "ExpeditionDonate_refresh")
end
function ExpeditionDonateView:onExit(  )
    unregisterScriptObserver(self, "ExpeditionDonate_refresh")
    unregisterScriptObserver(self, "ExpeditionDonate_select")
end
function ExpeditionDonateView:onClickInfo()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("386022"))
    PopupViewController:addPopupView(view)
end


return ExpeditionDonateView