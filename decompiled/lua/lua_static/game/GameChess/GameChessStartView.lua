--对战棋  开始界面
local GameChessStartView = class("GameChessStartView", PopupBaseView)

function GameChessStartView:create()
    local view = GameChessStartView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "GameChess_other")
    Drequire("game.GameChess.GameChessStartView_ui"):create(view, 1)
    if view:initView() then return view end
end

function GameChessStartView:ctor()
    self.ctrl = require("game.GameChess.GameChessController").getInstance()
    self.isMatch = true
end

function GameChessStartView:initView()
    tolua.cast(self.ui.m_progress, "cc.ProgressTimer")
    self.ui.m_titleTxt:setString(getLang("52045222"))
  
  
   return true
end
function GameChessStartView:refeshUI(ref)
    self.isMatch =true
    self.ui.m_lbState:setString(getLang(""))
    self.ui.m_lbStart:setString(getLang("52045201"))

    self.ui.m_lbLevel:setString("lv."..self.ctrl.level)
    local playerInfo = GlobalData:call("getPlayerInfo")
    local nameStr = playerInfo:getProperty("name")
    self.ui.m_lbName:setString(nameStr)
    local bannerName = playerInfo:getProperty("userBanner")
    local newBanner = CCCommonUtilsForLua:changeFlagByRegCountryCOK(bannerName)
    local banner = CCCommonUtilsForLua:call("getCountryIconByName", newBanner)
    local sf = CCLoadSprite:call("loadResource", banner)
    if sf then
        self.ui.m_sprFlag:setSpriteFrame(sf)
    end
    self.ui.m_progress:setPercentage( self.ctrl.curExp*100/self.ctrl.allExp)
    
    self.ui.m_lbExp:setString(getLang("52045275",self.ctrl.curExp,self.ctrl.allExp))

end

function GameChessStartView:onClickBtnStart()
    self.ui.m_btnStart:setEnabled(false)
    if  self.isMatch then
        self.ctrl:reqMatching(function ()
            self.ui.m_btnStart:setEnabled(true)
            self.ui.m_lbState:setString(getLang("52045205"))
            self.ui.m_lbStart:setString(getLang("52045211"))
        end)

    else
        self.ctrl:reqCancelMatching(function ()
            self.ui.m_btnStart:setEnabled(true)
            self.ui.m_lbState:setString("")
            self.ui.m_lbStart:setString(getLang("52045201"))
        end)
    end
    self.isMatch = not  self.isMatch 
end

function GameChessStartView:onClickBtnShop()
    local view = Drequire("game.GameChess.GameChessStoreView"):create()
    PopupViewController:addPopupInView(view)
end
function GameChessStartView:onClickBtnSkin()
    local view = Drequire("game.GameChess.GameChessSkinView"):create()
    PopupViewController:addPopupInView(view)
end
function GameChessStartView:onClickHelp()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52045221"))
	PopupViewController:addPopupView(view)
end
function GameChessStartView:onEnter()
    --self:setTitleName(getLang("52045222"))
    self.ctrl:reqData()
    registerScriptObserver(self, self.refeshUI, "GameChessStart_refresh")
end

function GameChessStartView:onExit()
   
    unregisterScriptObserver(self, "GameChessStart_refresh")
end



return GameChessStartView
