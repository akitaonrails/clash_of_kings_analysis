--对战棋  对战界面
local GameChessPlayerInfoView = class("GameChessPlayerInfoView", PopupBaseView)

function GameChessPlayerInfoView:create(data)
    local view = GameChessPlayerInfoView.new(data)
    CCLoadSprite:call("loadDynamicResourceByName", "GameChess_face")
    Drequire("game.GameChess.GameChessPlayerInfoView_ui"):create(view, 5)
    if view:initView(data) then return view end
end

function GameChessPlayerInfoView:ctor(data)
     self.leftTime = 5
end

function GameChessPlayerInfoView:initView(data)
 
    local myUid = PlayerInfoController:getUid()	 
     
    for i=1,2 do 
        local  playerInfo = data["player"..i]
        local index = myUid == playerInfo.uid and 1 or 2
        local newBanner = CCCommonUtilsForLua:changeFlagByRegCountryCOK(playerInfo.country)
        local banner = CCCommonUtilsForLua:call("getCountryIconByName", newBanner)
        local sf = CCLoadSprite:call("loadResource", banner)
        if sf then
            self.ui["m_sprBanner"..index]:setSpriteFrame(sf)
        end

        local pic = playerInfo.pic ~= "" and playerInfo.pic or "g044.png"
        local picVer = tonumber( playerInfo.picVer or 0)
        local uid = playerInfo.uid
        local picfraId =  playerInfo.picfraId or ""
        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, pic, picfraId, picVer, 106)
        self.ui["m_nodeHead"..index]:addChild(headIcon)

        self.ui["m_lbName"..index]:setString(playerInfo.name)
        self.ui["m_lbLevel"..index]:setString("Lv."..playerInfo.level)
         --执行动作
        self.ui["m_node"..i]:setScale(0.6)
        self.ui["m_node"..i]:stopAllActions()
        self.ui["m_node"..i]:runAction(cc.ScaleTo:create(0.2,1))
    end
  
   
    
    return true
end
function GameChessPlayerInfoView:onEnter()
    self.ui.m_titleTxt:setString(getLang("52045222"))
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
        self:updateTime(dt)
            end, 1, false))
    self:updateTime(0)
    registerScriptObserver(self, self.onEnterBackGround, "app.enter.background")
    registerScriptObserver(self, self.closeUI, "GameChess_gameEnd")
    CCCommonUtilsForLua:call("setHardExitEnabled", false)
end
function GameChessPlayerInfoView:closeUI()
    PopupViewController:call("removePopupView", self)
end
function GameChessPlayerInfoView:onEnterBackGround()
    --切到后台算断线
    self:closeUI()
    require("game.GameChess.GameChessController").getInstance():reqQuit()
    YesNoDialog:show(getLang("52045367"))
end
function  GameChessPlayerInfoView:updateTime(dt)
    if  self.leftTime > 0 then
        self.ui.m_lbLeftTime:setString(getLang("52045206",self.leftTime))
        --self.ui.m_lbLeftTime:setString(self.leftTime)
        self.leftTime = self.leftTime - 1

    else
        
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
        self:startGame()
    end
end
function GameChessPlayerInfoView:startGame()
    PopupViewController:call("removePopupView", self)
    local view = Drequire("game.GameChess.GameChessView"):create()
    PopupViewController:addPopupView(view)
end
function GameChessPlayerInfoView:onClickBack()
    self:startGame()
end
function GameChessPlayerInfoView:onExit()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    unregisterScriptObserver(self, "app.enter.background")
    unregisterScriptObserver(self, "GameChess_gameEnd")
    CCCommonUtilsForLua:call("setHardExitEnabled", true)
end



return GameChessPlayerInfoView
