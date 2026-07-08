
local TreasureMapActSelectLayer = class("TreasureMapActSelectLayer", cc.Node)

function TreasureMapActSelectLayer:ctor(setData)
	
	Drequire("game.FestivalActivities.TreasureMap.TreasureMapActSelectLayer_ui"):create(self, 0)
	
  self.setData = setData 
 
	self.controller = require("game.FestivalActivities.TreasureMap.TreasureMapActCtr").getInstance()
	self:initBase()
	
end

--setData ={localstr = "",msg = ""}

function TreasureMapActSelectLayer:create(setData)
	local node = TreasureMapActSelectLayer.new(setData)
	if node:initNode() then return node end
end

function TreasureMapActSelectLayer:initNode( )
	return true
end

function TreasureMapActSelectLayer:initBase()
     if CCCommonUtilsForLua:isIosAndroidPad()  then
           self:setScale(1)
        
      end


    local default = {
    	quality = {1,1,1,1,1,1},
    	mapType = {1,1,1,1,1},
    	isAllSelect = 1,

    }

     local localStr = ""
     if self.setData  then
         localStr = cc.UserDefault:getInstance():getStringForKey(self.setData.localStr, "")
     end
    
     if self.setData == nil or localStr == "" then
         self.selectData = default
     else


      	local json = require("CommonLib.dkjson")
		    local storeData = json.decode(localStr)		

     	   self.selectData = storeData
     end

     self:refreshUI(self.selectData)
     dump(localStr,"self.selectData-----")
     dump(self.selectData,"self.selectData----111-")
	
end


function TreasureMapActSelectLayer:refreshUI( data )
     

       ---左

       for i=1,6 do
       	  local isVisible = (data.isAllSelect == 1 or data.quality[i] == 1) and 1 or 0
          self.ui["m_lSelectSprite"..i]:setVisible(isVisible == 1)
           
       end


       ---右
       for i=1,5 do
          local isVisible = (data.isAllSelect == 1 or data.mapType[i] == 1) and 1 or 0
          self.ui["m_rSelectSprite"..i]:setVisible(isVisible == 1)

          
       end
     
     self.ui.m_allSelectSprite:setVisible(data.isAllSelect == 1)

end


function TreasureMapActSelectLayer:onEnter()
	
end

function TreasureMapActSelectLayer:onExit()
	
	
	
end
function TreasureMapActSelectLayer:refreshIsAllSelect( )
    local  isAllSelect = true
   for k,v in pairs(self.selectData) do
       if k == "quality" or  k == "mapType" then
          for i=1,#v do
              if v[i] == 0 then
                isAllSelect = false
                break
              end
          end


       end
   end
   self.selectData.isAllSelect = isAllSelect ==true and 1 or 0
   
end
function TreasureMapActSelectLayer:onRButtonClick ( pSender, event )

	 local tag = tolua.cast(pSender,"cc.Node"):getTag()
      if tag < 1 and tag > 5  then return end
      self.selectData.mapType[tag] =  self.selectData.mapType[tag] == 1 and 0 or 1
     self:refreshIsAllSelect()

      self:refreshUI( self.selectData)

	
end

function TreasureMapActSelectLayer:onLButtonClick ( pSender, event )
	-- body

	 local tag = tolua.cast(pSender,"cc.Node"):getTag()
     if tag < 1 and tag > 6  then return end
      
       self.selectData.quality[tag] =  self.selectData.quality[tag] == 1 and 0 or 1
        self:refreshIsAllSelect()
     self:refreshUI( self.selectData)
end
function TreasureMapActSelectLayer:onAllButtonClick( ... )

	  self.selectData.isAllSelect =  self.selectData.isAllSelect == 1 and 0 or 1

	  for i=1,#self.selectData.quality  do
	  	self.selectData.quality[i] = self.selectData.isAllSelect
	  end


	  for i=1,#self.selectData.mapType  do
	  	self.selectData.mapType[i] = self.selectData.isAllSelect
	  end

	 self:refreshUI(  self.selectData)
	
end
-- 点击信息
function TreasureMapActSelectLayer:onYesButtonClick()  
        

   --记录数据到本地

    local json = require("CommonLib.dkjson")			
    local newlocalStr = json.encode(self.selectData)	  
    local localStr = cc.UserDefault:getInstance():getStringForKey(self.setData.localStr, "")   
    if newlocalStr  ~= localStr then
       cc.UserDefault:getInstance():setStringForKey(  self.setData.localStr, tostring(newlocalStr))
    end  
   
    self.controller.forceFillter = {}
    
    if self.setData and  self.setData.okFunc then

         self.setData.okFunc()
    end
  
   self:removeFromParent()

	
end






return TreasureMapActSelectLayer