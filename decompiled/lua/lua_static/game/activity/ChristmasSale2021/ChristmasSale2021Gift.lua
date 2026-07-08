--圣诞特惠礼包界面
local ChristmasSale2021Gift = class("ChristmasSale2021Gift", cc.Layer)

function ChristmasSale2021Gift:ctor(size)
    self.ctrl = require("game.activity.ChristmasSale2021.ChristmasSale2021Ctl").getInstance()
end
function  ChristmasSale2021Gift:create(size)
    local view = ChristmasSale2021Gift.new(size)
    Drequire("game.activity.ChristmasSale2021.ChristmasSale2021Gift_ui"):create(view, 0, size)
    if view:initNode() then return view end
end
function ChristmasSale2021Gift:initNode()
   
   self.curIdx = 1
   self.ui.m_tbTitleBtn:registerScriptHandler(function(tab, cell) self:tableCellTitleTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
   self.ui.m_tbTitleBtn:setDelegate()
   self.ui.m_tbGift:unregisterScriptHandler(cc.TABLECELL_SIZE_FOR_INDEX)
   self.ui.m_tbGift:registerScriptHandler(function(tab, idx)  return self:cellSizeForGiftTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX) 
   self.ctrl:reqData()
   return true
end
function ChristmasSale2021Gift:cellSizeForGiftTable(tab, idx)
    local index = idx + 1
    local gradeInfo = self.ctrl.gradeInfo
    local gradeArr = gradeInfo[self.curIdx].gradeArr
   
    if gradeArr[index].type == "1" then
        return 640,250
    else
        return 640,270
    end
end
function ChristmasSale2021Gift:tableCellTitleTouched(tab, cell)
    if cell then
        local idx = cell:getIdx() + 1
        if idx == self.curIdx then return end
        local gradeInfo = self.ctrl.gradeInfo

        if gradeInfo[self.curIdx] then
            gradeInfo[self.curIdx].isSelect = false
        end
        self.curIdx = idx
        
        self:refreshUI()
    end
end

function ChristmasSale2021Gift:refreshUI()
    local gradeInfo = self.ctrl.gradeInfo
    if  table.isNilOrEmpty(gradeInfo) then return end
    if gradeInfo[self.curIdx] then
        gradeInfo[self.curIdx].isSelect = true
    end
    self.ui.m_lbScore:setString(getLang("9461727",self.ctrl.totalPoints))
    self.ui.m_lbGold:setString(getLang("140550",self.ctrl.totalGold))
   
    self.ui:setTableViewDataSource("m_tbTitleBtn",gradeInfo)
    --排序
    local gradeArr = gradeInfo[self.curIdx].gradeArr
    self:sortGift(gradeArr)
    for i,v in ipairs(gradeArr) do
        v.unlockPoints = gradeInfo[self.curIdx].unlockPoints
        v.gradeIndex = self.curIdx
    end
    self.ui:setTableViewDataSource("m_tbGift",gradeArr)
end
function ChristmasSale2021Gift:sortGift(data)
    --排序 可领奖 》 可购买 > 已领奖 》 达到购买上限
    table.sort(data,function (a,b)
        local alimitTimes = tonumber(a.limitTimes or -1)
        local blimitTimes = tonumber(b.limitTimes or -1)
        local areceiveTimes= tonumber(a.receiveTimes)
        local breceiveTimes= tonumber(b.receiveTimes)
        local isCanrewadA = areceiveTimes < alimitTimes or alimitTimes == -1
        local isCanrewadB = breceiveTimes < blimitTimes or blimitTimes == -1
        local orderA = isCanrewadA == true and 1 or 0
        local orderB = isCanrewadB == true and 1 or 0
        if orderA == orderB then
            return tonumber(a.index) < tonumber(b.index)
        else
            return orderA > orderB
        end
        
    end)
end
function ChristmasSale2021Gift:onPaymentBack()
    self.ctrl:reqData()
end

function ChristmasSale2021Gift:onEnter()
   
    LiBaoController.getInstance():getLibaoPayedOkViewEvent():add(self.onPaymentBack,self)
    registerScriptObserver(self, self.refreshUI, "ChristmasSale2021_refresh")
end

function ChristmasSale2021Gift:onExit()
    LiBaoController.getInstance():getLibaoPayedOkViewEvent():remove(self.onPaymentBack,self)
    unregisterScriptObserver(self, "ChristmasSale2021_refresh")
end

function ChristmasSale2021Gift:onClickInfo()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("9461721"))
	PopupViewController:addPopupView(view)
end




return ChristmasSale2021Gift
