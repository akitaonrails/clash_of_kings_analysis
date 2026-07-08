--盲盒 竞猜界面
local oneItemWidth = 150
local BlindBoxGuessNewView = class("BlindBoxGuessNewView", function( )
	  return PopupBaseView:create()
end)

function  BlindBoxGuessNewView:ctor()
	self.ctrl = require("game.activity.BlindBox.BlindBoxCtl").getInstance()
end

function BlindBoxGuessNewView:create(info, data)
	local view = BlindBoxGuessNewView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_face")
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_newView")
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_newView2")
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_newView3")
	Drequire("game.activity.BlindBox.BlindBoxGuessNewView_ui"):create(view, 0)
    if view:initNode(info, data) then return view end
end

function BlindBoxGuessNewView:initNode(info, data )
    self.m_info = info
	self:setStyle(info)
    self.guessEndTime = tonumber(data.quizEndTIme)/1000
    self.guessId = data.quizRewardId
    self.boxId = data.infoDic.rewardId
    self.shareId = data.shareId
    self.boxUid = data.infoDic.boxUid
    self:refreshUI()
    return true
end
function BlindBoxGuessNewView:reqGuess(boxId,rewardId)
    self.ctrl:reqGuessByGroupId(self.m_info.groupId, self.boxUid,boxId,rewardId ,function (tbl)
         for i,v in ipairs(self.guessdata) do
             if v.rewardId == rewardId then
                v.votes = tonumber(tbl.quizNum)
             else
                v.votes = nil
             end
         end
         local offest = self.ui.m_listTableView:getContentOffset()
         self.ui:setTableViewDataSource("m_listTableView",self.guessdata )
         if offest.x <= 0 then
            self.ui.m_listTableView:setContentOffset(cc.p(offest.x,offest.y ))
         end
     end)
end

function BlindBoxGuessNewView:refreshUI()
    -- if table.isNilOrEmpty(self.ctrl.commonPool) then
    --     return
    -- end
   
    self.guessdata = {}
    local function insertData(pool)
        for i,v in ipairs(pool) do
            local info = {isCard = true,rewardId = v.rewardId,votes = -1,guessEndTime =  self.guessEndTime,guessCallBack = function ()
                 self:reqGuess(self.boxId,v.rewardId)
            end}
            
            if self.guessId  then
                info.votes = v.rewardId == self.guessId and 1 or 0
            end
            table.insert(self.guessdata ,info)
        end
    end
    insertData(self.m_info.specialPool)
    insertData(self.m_info.commonPool)
    self.ui:setTableViewDataSource("m_listTableView",self.guessdata )
    if not self.entry and self.guessEndTime then
		self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
			self:updateTime(dt)
			 end, 1, false))
		self:updateTime(0)
	end
end
---竞猜倒计时
function BlindBoxGuessNewView:updateTime(dt)
	if not self.guessEndTime then return end
	 local leftTime = self.guessEndTime -  getTimeStamp()
	if leftTime > 0 then
		self.ui.m_lbTime:setString( getLang("9461753",CC_SECTOA(leftTime)))
	else
        self.ui:setTableViewDataSource("m_listTableView",self.guessdata )
        self.ui.m_lbTime:setString( getLang("9461753",CC_SECTOA(0)))
        if  self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
	end
	
end
--分享盒子的人打开盒子时，推送给参与竞猜人的消息，弹出竞猜结果界面
function BlindBoxGuessNewView:popResultView(ref)
    if not ref then return end
    local data =  dictToLuaTable(ref)
    if data.shareId == self.shareId then
        local view = Drequire("game.activity.BlindBox.BlindBoxResultNewView"):create(self.m_info, BOX_OPEN_TYPE.ONE_GUESS ,data)
        PopupViewController:addPopupView(view)
    end
   
end

function BlindBoxGuessNewView:onEnter( )
    self:setTitleName(self.ctrl:getCellName(self.m_info.name))
    registerScriptObserver(self, self.refreshUI, "BlindBox_refresh")
    registerScriptObserver(self, self.popResultView, "BlindBox_open")
    registerScriptObserver(self, self.refreshUI, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
function BlindBoxGuessNewView:onExit( )
	if  self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
    unregisterScriptObserver(self, "BlindBox_refresh")
    unregisterScriptObserver(self, "BlindBox_open")
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
function  BlindBoxGuessNewView:onClickBtnPetList()

	
end
function BlindBoxGuessNewView:onClickHelp()
	
	
	
end

function BlindBoxGuessNewView:setStyle(info)
	local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("BlindBox_main_tujian_bg_"..info.name..".png")
	if not frame  then
		return
	end
	self.ui.m_spBg:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_tujian_bg_"..info.name..".png"))
    self.ui.m_spShaiZi:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_shaizi_"..info.name..".png"))
    for i=1,2 do
		self.ui["m_spScoreLight"..i]:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_score_light_"..info.name..".png"))
	end
end

return BlindBoxGuessNewView
