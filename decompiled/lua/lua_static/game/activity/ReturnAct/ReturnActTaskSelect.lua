---回归活动
local ReturnActTaskSelect = class("ReturnActTaskSelect", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")


function ReturnActTaskSelect:ctor(size) 
   Drequire("game.activity.ReturnAct.ReturnActTaskSelect_ui"):create(self, 0,size)
end

function ReturnActTaskSelect:create(size,bigRewardPool)
    local node = ReturnActTaskSelect.new(size)
	if node:initNode(bigRewardPool) then return node end
end
function ReturnActTaskSelect:initNode( bigRewardPool)	
    self.ctrl = require("game.activity.ReturnAct.ReturnActCtl").getInstance()
    self.ctrl:setGuidePic(3,self.ui.m_nodeGuide)
    self:registerTouch()
    self.items = {}
   -- bigRewardPool = "254020;254020;254020;254020"
    self.pool = string.split(bigRewardPool,";")
    self.ctrl:setTimeLeft(self.ui.m_lbTime)
    return true
end
function ReturnActTaskSelect:refreshUI()
    local width = 0
    local tap = 105
    local pool =  self.pool
    for i,v in ipairs(pool) do
        local reward = GlobalData:call("getCachedRewardData", tostring(v))
        local rewardData = arrayToLuaTable(reward)
        if not table.isNilOrEmpty(rewardData) then
            local item = Drequire("game.activity.ReturnAct.ReturnActRewardCell"):create()
			item:refreshCell(rewardData[1])
			item:setAnchorPoint(ccp(0.5, 0.5))
			self.ui.m_nodeSelcet:addChild(item)
            item:setPositionX(tap*(i-1))
            width = tap*(i-1)
            table.insert(self.items,item)
        end
    end
    if table.isNilOrEmpty(self.items) then
        return
    end
    self.ui.m_nodeSelcet:setPositionX(320 - width/2)
    if not  self.selectSpr then
       self.selectSpr = CCLoadSprite:createSprite("ReturnAct_12.png")
       self.ui.m_nodeSelcet:addChild(self.selectSpr)
       self.selectSpr:setPosition(self.items[1]:getPosition())
       self.selectSpr:setScale(0.7)
       self.selectId = pool[1]
    end
end
function ReturnActTaskSelect:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
           self:onTouchEnded(x, y)
        end
     end
     self.ui.m_layerTouch:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
     self.ui.m_layerTouch:registerScriptTouchHandler(touchHandle)
     self.ui.m_layerTouch:setTouchEnabled(true)
     self.ui.m_layerTouch:setSwallowsTouches(true)
end

function ReturnActTaskSelect:onTouchBegan( x,y )
    if  self.ui.m_layerTouch:isVisible(true) and  touchInside( self.ui.m_layerTouch, x, y) then
        self.startTouchPt = cc.p(x, y)
        for i,item in ipairs(self.items) do
            if  touchInside(item, x, y) then
                if self.selectId ~= self.pool[i] then
                    self.selectId =  self.pool[i]
                    self.selectSpr:setPosition(self.items[i]:getPosition())
                end
                break
                
            end
        end
        return true
    end
    return false

end
function ReturnActTaskSelect:onTouchEnded(x,y)
  
end


function ReturnActTaskSelect:onClickBtnSelect()
    self.ui.m_btnSelect:setEnabled(false)
    self.ctrl:reqSelectReward( self.selectId)
  
end





return ReturnActTaskSelect