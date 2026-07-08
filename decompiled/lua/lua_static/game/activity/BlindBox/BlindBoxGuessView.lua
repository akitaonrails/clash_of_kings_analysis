--盲盒 竞猜界面
local oneItemWidth = 150
local BlindBoxGuessView = class("BlindBoxGuessView", function( )
	  return PopupBaseView:create()
end)

function  BlindBoxGuessView:ctor()
	self.ctrl = require("game.activity.BlindBox.BlindBoxCtl").getInstance()
end

function BlindBoxGuessView:create(data)
	local view = BlindBoxGuessView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_face")
	Drequire("game.activity.BlindBox.BlindBoxGuessView_ui"):create(view, 0)
    if view:initNode(data) then return view end
end

function BlindBoxGuessView:initNode(data )
    self.guessEndTime = tonumber(data.quizEndTIme)/1000
    self.guessId = data.quizRewardId
    self.boxId = data.infoDic.rewardId
    self.shareId = data.shareId
    self.boxUid = data.infoDic.boxUid
    self:refreshUI()
    return true
end
function BlindBoxGuessView:reqGuess(boxId,rewardId)
    self.ctrl:reqGuess( self.boxUid,boxId,rewardId ,function (tbl)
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

function BlindBoxGuessView:refreshUI()
    if table.isNilOrEmpty(self.ctrl.commonPool) then
        return
    end
   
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
    insertData(self.ctrl.specialPool)
    insertData(self.ctrl.commonPool)
    self.ui:setTableViewDataSource("m_listTableView",self.guessdata )
    if not self.entry and self.guessEndTime then
		self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
			self:updateTime(dt)
			 end, 1, false))
		self:updateTime(0)
	end
end
---竞猜倒计时
function BlindBoxGuessView:updateTime(dt)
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
function BlindBoxGuessView:popResultView(ref)
    if not ref then return end
    local data =  dictToLuaTable(ref)
    if data.shareId == self.shareId then
        if self.m_theme then
            view = Drequire("game.activity.BlindBox.BlindBoxResultView"):createWithTheme(self.m_theme, BOX_OPEN_TYPE.ONE_GUESS,data )
        else
            view = Drequire("game.activity.BlindBox.BlindBoxResultView"):create(BOX_OPEN_TYPE.ONE_GUESS,data )
        end
        PopupViewController:addPopupView(view)
    end
   
end

function BlindBoxGuessView:onEnter( )
    self:setTitleName(getLang("9461735"))
    registerScriptObserver(self, self.refreshUI, "BlindBox_refresh")
    registerScriptObserver(self, self.popResultView, "BlindBox_open")
    registerScriptObserver(self, self.refreshUI, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
function BlindBoxGuessView:onExit( )
	if  self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
    unregisterScriptObserver(self, "BlindBox_refresh")
    unregisterScriptObserver(self, "BlindBox_open")
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
function  BlindBoxGuessView:onClickBtnPetList()

	
end
function BlindBoxGuessView:onClickHelp()
	
	
	
end

function BlindBoxGuessView:createWithTheme(theme, data)
    local view = BlindBoxGuessView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_face")
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_newView")
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_newView2")
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_newView3")
    Drequire("game.activity.BlindBox.BlindBoxGuessNewView_ui"):create(view, 0)
    if view:initNodeWithTheme(theme, data) then
        return view
    end
end
function BlindBoxGuessView:initNodeWithTheme(theme, data)
    self.m_theme = theme
    self:setStyle(theme)
    self:initNode(data)
    return true
end
function BlindBoxGuessView:setStyle(theme)
	local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("BlindBox_main_tujian_bg_"..theme..".png")
	if not frame  then
		return
	end
	self.ui.m_spBg:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_tujian_bg_"..theme..".png"))
    self.ui.m_spShaiZi:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_shaizi_"..theme..".png"))
    for i=1,2 do
		self.ui["m_spScoreLight"..i]:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_score_light_"..theme..".png"))
	end
end

return BlindBoxGuessView
