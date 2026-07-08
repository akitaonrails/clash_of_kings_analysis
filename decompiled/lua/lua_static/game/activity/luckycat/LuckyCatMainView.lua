--欢乐招财猫

local LuckyCatMainView = class("LuckyCatMainView", function()
  return PopupBaseView:call("create")
end)

function LuckyCatMainView:create()
  local view = LuckyCatMainView:new()

  local winSize = GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.activity.luckycat.LuckyCatMainView_ui"
	local height = GlobalDataCtr.LoadLayerByCokPayment(path,view,1,winSize,66,"m_rootNode")

  if view:initView() == false then
    return nil
  end
  return view
end

function LuckyCatMainView:initView()


  CCLoadSprite:doResourceByCommonIndex(3, true)
  CCLoadSprite:call("loadDynamicResourceByName", "LuckyCat_face")
  CCLoadSprite:call("loadDynamicResourceByName", "LuckyCat1_face")
  self.ctl = require("game.activity.luckycat.LuckyCatController").getInstance()
  self.skipAnim = false

  self.ui.m_titleTxt:setString(getLang("9461860")) --9461860=欢乐招财猫

  self.ctl:getData(function(data)
    --刷新视图
    dump(data)
    -- self.ui.m_ballNum:setString(data.ballNum) --9461865=猫猫币
    self.ui.m_coinNum:setString(self.ctl:getCoinNum()) --data.raffleCoins) --9461864=招财币

    self.ui.m_onceCoinTxt:setString(data.costs[1])
    self.ui.m_tenCoinTxt:setString(data.costs[10])

    if self.entry then
      unscheduleLuaScriptFunc(self.entry)
      self.entry = nil
    end
    self.entry = scheduleLuaScriptFunc(self, self.updateTime)
  end)

  CCCommonUtilsForLua:setButtonTitle(self.ui.m_shopBtn, "\n\n\n\n\n"..getLang("351402") ) --351402=兑换商店
  self.ui.m_onceCoinTitle:setString( getLang("9461862", 1) )
  self.ui.m_tenCoinTitle:setString( getLang("9461862", 10) )
  -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOnce, getLang("9461862", 1)) --data.costs[1])) --9461862=招{0}次
  -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTen, getLang("9461862", 10)) --data.costs[2]))
  self.ui.m_skipanimTxt:setString(getLang("176871"))--176871=跳过动画
  self.ui.m_skipAnimIcon:setVisible(self.skipAnim)

  self.ctl.canRaffle = true
  return true
end

function LuckyCatMainView:requestCoinCount()
  self.ui.m_coinNum:setString(self.ctl:getCoinNum())
end

function LuckyCatMainView:onGetRaffleData()
  --收到抽奖数据，播放动画，然后弹出抽奖界面
  local data = self.ctl.raffleData

  if self.skipAnim then --跳过动画
    self.ctl:openResultView(data)
    -- self.ctl.canRaffle = true
    return
  end
  --动画播放完成回调下面的逻辑
  if data.special == "1" then --高级奖励
    if self.anim then 
      self.anim:removeFromParent()
    end
    if self.catHand then 
      self.catHand:removeFromParent()
    end
    local atlasfile = "sk_cat_face.atlas"
    local jsonfile = "gaojiDJ.json"
    local anim = utils.createSpineAnimation(atlasfile, jsonfile)
    if anim then
        self.ui.m_cat:addChild(anim)
        anim:setAnimation(0, "diji2", true)
        self.anim = anim
    end

    --出球动画
    local atlasfile = "sk_cat_face.atlas"
    local jsonfile = "bigqiu.json"
    local anim = utils.createSpineAnimation(atlasfile, jsonfile)
    if anim then
        self.ui.m_cat:addChild(anim)
        local function spineEventComplete(event)
          anim:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
          anim:removeFromParent()
          self.ctl:openResultView(data)
          --换回普通动画
          self:playCatStand()
          -- self.ctl.canRaffle = true
        end
        anim:registerSpineEventHandler(function(event) spineEventComplete(event) end, spEventType.SP_ANIMATION_COMPLETE)
        anim:setAnimation(0, "dan", false)
    end
    return
  end
  --普通奖励
  --出球动画
  local atlasfile = "sk_cat_face.atlas"
  local jsonfile = "DJchuqiu.json"
  local anim = utils.createSpineAnimation(atlasfile, jsonfile)
  if anim then
      self.ui.m_cat:addChild(anim)
      local function spineEventComplete(event)
        anim:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
        anim:removeFromParent()
        self.ctl:openResultView(data)
        -- self.ctl.canRaffle = true
      end
      anim:registerSpineEventHandler(function(event) spineEventComplete(event) end, spEventType.SP_ANIMATION_COMPLETE)
      anim:setAnimation(0, "dan", false)
  end
end

--抽奖
function LuckyCatMainView:raffle(isTen)
  if self.ctl.canRaffle ~= true then return end
  self.ctl.canRaffle = false
  if self.catHand and self.skipAnim==false then 
    -- local function spineEventComplete(event)
    --   if self.catHand then 
    --     self.catHand:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
    --     self.catHand:setAnimation(0, "shouXH", true)
    --   end
    -- end
    -- self.catHand:registerSpineEventHandler(function(event) spineEventComplete(event) end, spEventType.SP_ANIMATION_COMPLETE)
    self.catHand:setAnimation(0, "anniu", false)
  end
  self.ctl:raffle(isTen)
end

--抽一次
function LuckyCatMainView:onRaffleOnce()
  self:raffle(false)
end

--抽十次
function LuckyCatMainView:onRaffleTen()
  self:raffle(true)
end

--选购道具
function LuckyCatMainView:onBuyClick()
  self.ctl:openShop()
end

function LuckyCatMainView:onGift()
  self.ctl:openGift()
end

--跳过动画
function LuckyCatMainView:onSkipAnim()
  self.skipAnim = not self.skipAnim
  self.ui.m_skipAnimIcon:setVisible(self.skipAnim)
end

function LuckyCatMainView:onClickBtnFaq()
  local params = {}
  params.title = getLang("102271")  --102271=详情
  params.info = getLang("9461863")
  local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
  PopupViewController:addPopupView(view)
end

function LuckyCatMainView:updateTime()
  --182078=剩余时间:{0}
  if self.ctl.activityEndTime >= 0 then
    self.ui.m_time:setString(getLang("182078", CC_SECTOA(self.ctl.activityEndTime)))
    self.ctl.activityEndTime = self.ctl.activityEndTime - 1
  else
    if self.entry then
      unscheduleLuaScriptFunc(self.entry)
      self.entry = nil
    end
  end
end

function LuckyCatMainView:playCatStand()
  if self.anim and self.anim:getParent() ~= nil then 
    self.anim:removeFromParent()
  end
  local atlasfile = "sk_cat_face.atlas"
  local jsonfile = "djdj.json"
  local anim = utils.createSpineAnimation(atlasfile, jsonfile)
  if anim then
      self.ui.m_cat:addChild(anim)
      anim:setAnimation(0, "dj", true)
      self.anim = anim
  end

  self.catHand = utils.createSpineAnimation(atlasfile, jsonfile)
  if self.catHand then 
    self.ui.m_cat:addChild(self.catHand)
    self.catHand:setAnimation(0, "shouXH", true)
  end
end

function LuckyCatMainView:onEnter()
  self:playCatStand()
  -- registerScriptObserver(self, self.requestCoinCount, MSG_REFREASH_TOOL_DATA)

  local function onGetToolChange( ref )
		self:requestCoinCount()
	end
  local handler2 = self:registerHandler(onGetToolChange)
  CCSafeNotificationCenter:registerScriptObserver(self,  handler2, "msg.tool.change")
  registerScriptObserver(self, self.onGetRaffleData, "LuckyCatController_getraffle")
end

function LuckyCatMainView:onCleanup()
  unregisterScriptObserver(self, "LuckyCatController_getraffle")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.tool.change")
   
end

function LuckyCatMainView:onExit()
  -- unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.tool.change")
  unregisterScriptObserver(self, "LuckyCatController_getraffle")
  if self.entry then
    unscheduleLuaScriptFunc(self.entry)
    self.entry = nil
  end
end

return LuckyCatMainView
