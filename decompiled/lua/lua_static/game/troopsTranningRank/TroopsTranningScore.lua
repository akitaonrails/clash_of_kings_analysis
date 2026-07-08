
--厉兵秣马活动 翻牌鉴宝界面

local TroopsTranningScore = class("TroopsTranningScore", function()
        return PopupBaseView:create()
    end)

function TroopsTranningScore:ctor()
    
end

function TroopsTranningScore:create()
    local view = TroopsTranningScore.new()
   
    Drequire("game.troopsTranningRank.TroopsTranningScore_ui"):create(view, 0)
    if view:initView(data) then return view end
end
function TroopsTranningScore:initView()
    
    local ctrl = require("game.troopsTranningRank.TroopsTranningRankController").getInstance()
  
    self:registerTouch()

    self.ui.m_lbTotalScore:setString(getLang("52145712",ctrl.totalScore))

    local scores = {ctrl.soldierScore,ctrl.soldierStrenScore,ctrl.skillStrengthenScore,ctrl.donateScore,ctrl.donateGoldScore}
    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", ctrl.actId, "para2")
    --para2 = "52145713;7,28|52145714;7,28|52145715;7,28|52145716"
    if para2 == "" then
       return true
    end
    local scoreData ={}
    local temp = string.splitNSep(para2,"|;,")
    for i,v in ipairs(temp) do
      local data = { title =  getLang(v[1][1],(scores[i] or 0 ))}
        if #v >1 then
            data.goParam=v[2]
        end
        table.insert(scoreData,data)
    end

    self.ui:setTableViewDataSource("m_listTableView", scoreData)
    self.ui.m_listTableView:setTouchEnabled(#scoreData > 4)
    return true
end
function TroopsTranningScore:registerTouch( ... )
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



  function TroopsTranningScore:onTouchBegan( x,y )
    if not touchInside(self.ui.m_touchLayer, x, y) then
      return true
    end
    return false
  end
  
  
  function TroopsTranningScore:onTouchEnded( x,y )
    if not touchInside(self.ui.m_touchLayer, x, y) then
        PopupViewController:call("removePopupView", self)
    end
  end
  
  function TroopsTranningScore:onCloseButtonClick( ... )
      PopupViewController:call("removePopupView", self)
  end 



  function TroopsTranningScore:onExit()
      
  end

  function TroopsTranningScore:onEnter()
      
  end





return TroopsTranningScore
