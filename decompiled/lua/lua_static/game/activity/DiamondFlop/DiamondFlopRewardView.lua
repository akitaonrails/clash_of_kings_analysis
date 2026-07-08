
--钻石翻牌活动 翻牌鉴宝界面
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local DiamondFlopRewardView = class("DiamondFlopRewardView", function()
        return PopupBaseView:create()
    end)

function DiamondFlopRewardView:ctor()
    
end

function DiamondFlopRewardView:create(data)
    local view = DiamondFlopRewardView.new(data)
   
    Drequire("game.activity.DiamondFlop.DiamondFlopRewardView_ui"):create(view, 0)
    if view:initView(data) then return view end
end
function DiamondFlopRewardView:initView(data)
    self.rewards = data.rewards
    self.ui.m_lbTitle:setString(getLang(data.title or "52132122"))
  
    self:registerTouch()
    self:getRewardBack()
     return true
end
function DiamondFlopRewardView:registerTouch( ... )
    -- body
       local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
          self:onTouchEnded(x, y)
        end
     end
    
     self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
     self.ui.m_touchLayer:setTouchEnabled(true)
     self.ui.m_touchLayer:setSwallowsTouches(true)
  
  end



  function DiamondFlopRewardView:onTouchBegan( x,y )
    if not touchInside(self.ui.m_touchLayer, x, y) then
      return true
    end
    return false
  end
  
  
  function DiamondFlopRewardView:onTouchEnded( x,y )
    if not touchInside(self.ui.m_touchLayer, x, y) then
        PopupViewController:call("removePopupView", self)
    end
  end
  
  function DiamondFlopRewardView:onCloseButtonClick( ... )
      PopupViewController:call("removePopupView", self)
  end 

  function DiamondFlopRewardView:getRewardBack()
    local list = {}
    for i,v in ipairs(self.rewards) do
        local rewardIds = v.rewardIds
      
        for i,v in ipairs(rewardIds) do
          local reward = GlobalData:call("getCachedRewardData", tostring(v))
            if reward == nil then
               table.insert(list,v)
            end
        end
    end
    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    else
        self.ui:setTableViewDataSource("m_listTableView", self.rewards)
    end
  end

  function DiamondFlopRewardView:onExit()
      unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
  end

  function DiamondFlopRewardView:onEnter()
      registerScriptObserver(self, self.getRewardBack, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
  end





return DiamondFlopRewardView
