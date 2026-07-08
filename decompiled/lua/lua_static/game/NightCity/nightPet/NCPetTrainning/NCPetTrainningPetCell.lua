--宠物训练 宠物cell

local NCPetTrainningPetCell = class("NCPetTrainningPetCell", function()
    return CCTableViewCell:new() 
end)
function NCPetTrainningPetCell:initCell()
    self.ctrl = require("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningCtl").getInstance()
    self:registerTouch()
end
function NCPetTrainningPetCell:create(info,idx)
    local view = NCPetTrainningPetCell.new()
    Drequire("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningPetCell_ui"):create(view, 0)
    view:initCell()
    view:refreshCell(info,idx)
    return view
end
function NCPetTrainningPetCell:refreshCell( info, idx )
    self.idx = idx +1
    self.ui.m_nodeTitle:setVisible(info.title ~= nil)
    self.ui.m_nodeItems:setVisible(info.title == nil)
    self.ui.m_touchLayer:setVisible(info.title == nil)
    self.info = info
    if not info.title then
        local NCPetTrainningPetItem = Drequire("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningPetItem")
        for i=1,4 do
            self.ui["m_nodeItem"..i]:setVisible(info[i]~=nil)
            if info[i]~=nil then
                if not self["item"..i] then
                    self["item"..i] = NCPetTrainningPetItem:create()
                    self.ui["m_nodeItem"..i]:addChild(self["item"..i])
                end
                local petInfo = self.ctrl.petModel:getPetObjById(info[i].petId)
                self["item"..i]:refreshCell(petInfo,info[i].isSelect, self.idx, i )
            end
        end
    else
        self.ui.m_lbTitle:setString(info.title)
    end
   
end
function NCPetTrainningPetCell:registerTouch( ... )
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
     self.ui.m_touchLayer:setSwallowsTouches(false)
  
  end
  
  function NCPetTrainningPetCell:onTouchBegan( x,y )
    
      if self.ui.m_touchLayer:isVisible() and  touchInside(self.ui.m_touchLayer, x, y) then
          return true
      end
    
    
    return false
  end
  
function NCPetTrainningPetCell:onTouchEnded( x,y ) 
    for i,v in ipairs(  self.info) do
      
        if  touchInside(self.ui["m_nodeItem"..i], x, y)   then
            SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
            v.isSelect = true
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(v.petId),"petId")
            dict:setObject(CCInteger:create( self.idx),"cellIdx")
            dict:setObject(CCInteger:create( i),"index")
            CCSafeNotificationCenter:postNotification( "NCPetTrainningPetCell_select",dict)
            break
        end
    end
end


function NCPetTrainningPetCell:onEnter()
   
end

function NCPetTrainningPetCell:onExit()
   
end



return NCPetTrainningPetCell
