local DragonSoulTreasureSkillView = class("DragonSoulTreasureSkillView", cc.Layer)




function DragonSoulTreasureSkillView:ctor()
   CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
   CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
   CCLoadSprite:call("loadDynamicResourceByName", "DragonSoulTreasure_face")
	
	  Drequire("game.NewDragon.NewDragon_V2.DragonSoulTreasureSkillView_ui"):create(self, 0)
	
    self.controller =  require("game.NewDragon.NewDragon_V2.DragonSoulTreasureCtr").getInstance()
    self.subType = EDragonSkillType.Battle
end

function DragonSoulTreasureSkillView:create()
	local node = DragonSoulTreasureSkillView.new()
	if node:initNode() then return node end
end

function DragonSoulTreasureSkillView:initNode( )
 
  local function touchHandle( eventtype, x, y )
  	-- dump(eventtype,"eventtype----")
    if eventtype == "began" then
      return self:onTouchBegan(x, y)  
    elseif(eventtype == "ended")  then
     return self:onTouchEnded(x, y)
    end
    	
  end
  self:registerScriptTouchHandler(touchHandle)
  self:setTouchEnabled(true)	   
  self:setSwallowsTouches(true)   
  self:refreshView()

	return true
end

function DragonSoulTreasureSkillView:refreshView()
    local allList = self.controller:getAllskillList()
    dump(allList)
    local showData = {}
    local temp = {}
    for _, union in ipairs(allList) do
      for _, skillId in ipairs(union) do
        local subtype = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(skillId), "subtype"))
        if subtype == self.subType then
          table.insert(temp, skillId)

          if table.getn(temp) == 4 then
            table.insert(showData, temp)
            temp = {}            
          end
        end
      end
    end

    if table.getn(temp) > 0 then
      table.insert(showData, temp)
    end
    self.ui:setTableViewDataSource("m_tableview",  showData)
end

function DragonSoulTreasureSkillView:onTouchBegan(x, y)
  if touchInside(self, x, y) then
    self.startPoint = cc.p(x,y)
    return true
  end
end

function DragonSoulTreasureSkillView:onTouchEnded(x,y)
	if not touchInside(self.ui.m_tableview, x, y) and  (not touchInside(self.ui.m_tableview, self.startPoint.x, self.startPoint.y) )then
		self:removeFromParent()
	end
end

function DragonSoulTreasureSkillView:onEnter( )
 
end

function DragonSoulTreasureSkillView:onExit( )
  
end

function DragonSoulTreasureSkillView:onClickPage1()
  self.ui.m_pageBtn1:setEnabled(false)
  self.ui.m_pageBtn2:setEnabled(true)
  self.ui.m_pageBtn3:setEnabled(true)

  self.subType = EDragonSkillType.Battle
  self:refreshView()
end

function DragonSoulTreasureSkillView:onClickPage2()
  self.ui.m_pageBtn1:setEnabled(true)
  self.ui.m_pageBtn2:setEnabled(false)
  self.ui.m_pageBtn3:setEnabled(true)

  self.subType = EDragonSkillType.Develop
  self:refreshView()
end

function DragonSoulTreasureSkillView:onClickPage3()
  self.ui.m_pageBtn1:setEnabled(true)
  self.ui.m_pageBtn2:setEnabled(true)
  self.ui.m_pageBtn3:setEnabled(false)

  self.subType = EDragonSkillType.Assist
  self:refreshView()
end

return DragonSoulTreasureSkillView