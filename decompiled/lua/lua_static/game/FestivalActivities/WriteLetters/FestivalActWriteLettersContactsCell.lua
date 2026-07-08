local FestivalActWriteLettersContactsCell = class("FestivalActWriteLettersContactsCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)





function FestivalActWriteLettersContactsCell:create(info)
	local cell = FestivalActWriteLettersContactsCell.new()
    Drequire("game.FestivalActivities.WriteLetters.FestivalActWriteLettersContactsCell_ui"):create(cell)
    cell:refreshCell(info)


    cell:registerTouch()

   return cell	
end
function FestivalActWriteLettersContactsCell:registerTouch( ... )
  -- body
     local function touchHandle(eventType, x, y)
      if eventType == "began" then
        return self:onTouchBegan(x, y)
      elseif eventType == "ended" then
        self:onTouchEnded(x, y)
      end
   end
  
   self.ui.m_touchlayer:registerScriptTouchHandler(touchHandle)
   self.ui.m_touchlayer:setTouchEnabled(true)
   self.ui.m_touchlayer:setSwallowsTouches(false)

end
	
function FestivalActWriteLettersContactsCell:ctor()
	 self.controller = require("game.FestivalActivities.WriteLetters.FestivalActWriteLettersCtr").getInstance()
	
end


function FestivalActWriteLettersContactsCell:refreshCell(info,index)
	self.info = info

	self.ui.m_titleNode:setVisible(info.title ~= nil)
	self.ui.m_playerNode:setVisible(info.title == nil)


	if self.info.title then
	    self.ui.m_lbTitle:setString(getLang(info.title))
	    self.ui.m_sprSelectTitle:setRotation(info.titleType == self.controller.curContactType and 90 or 0)
	else
		self:refreshPlayerCell(info)
	end
	

  
	
	
end

function FestivalActWriteLettersContactsCell:touchFunc()
	   if self.info.title ~= nil then
	   	    if self.info.titleType == self.controller.curContactType then
              self.controller.curContactType = 0
          else
             self.controller.curContactType = self.info.titleType 
           
          end
           self.controller:refreshContactData()     

            


	   end
	 
     
       
end



function FestivalActWriteLettersContactsCell:setSelect( isVisible )
	-- body
      self.ui.m_sprSelectTitle:setVisible(isVisible)
end




function FestivalActWriteLettersContactsCell:onEnter()
     registerScriptObserver(self, self.refresh, "FestivalActWriteLettersContactsPlayer_touch")
end

function FestivalActWriteLettersContactsCell:onExit()	


    unregisterScriptObserver(self, "FestivalActWriteLettersContactsPlayer_touch")
end



-------------------------------------------------------------------------


function FestivalActWriteLettersContactsCell:refreshPlayerCell(info)
 ---刷新ui
 
  self.info = info
  for i=1,4 do
       self.ui["m_node"..i]:setVisible(info[i] ~= nil)
       self.ui["m_nodeHead"..i]:removeAllChildren()
       
       if info[i] then
          local headImgNode = HFHeadImgNode:call("create")
          local url = ""
          if info[i].headPicUrl then
             url = info[i].headPicUrl
          end
          if  info[i].picVer and CCCommonUtilsForLua:call("isUseCustomPic", info[i].picVer) then
              url = CCCommonUtilsForLua:call("getCustomPicUrl", info[i].uid, info[i].picVer)
          end

          if url ~= "" then
               headImgNode:call("initHeadImgUrl2", self.ui["m_nodeHead"..i],url , 1.0, 60, true)
          else
              local pic = info[i].pic == nil and "g044.png"  or info[i].pic..".png"
              local image = CCLoadSprite:call("createSprite",pic)
              CCCommonUtilsForLua:call("setSpriteMaxSize", image, 60, true)
              self.ui["m_nodeHead"..i]:addChild(image)


          end


           --是否选择
           local  str = info[i].union ~= "" and "("..info[i].union..")"..info[i].name or info[i].name
         
           self.ui["m_lbName"..i]:setString(str)
           self.ui["m_sprSelect"..i]:setVisible(info[i].uid == self.controller.curContactUid)
       end
         
  end

  
	
end




  function FestivalActWriteLettersContactsCell:onTouchBegan( x,y )
  for i,v in ipairs( self.info) do
    if  touchInside(self.ui["m_sprBg"..i], x, y) then
      return true
    end
  end
  
  return false
end

function FestivalActWriteLettersContactsCell:onTouchEnded( x,y )
  if self.info.title ~= nil then return end
  for i,v in ipairs( self.info) do
    if  touchInside(self.ui["m_sprBg"..i], x, y) and  self.controller.curContactUid ~= v.uid then
        self.controller.curContactUid = self.info[i].uid
        self.controller.curContactName = self.info[i].name
        CCSafeNotificationCenter:postNotification("FestivalActWriteLettersContactsPlayer_touch")
    end
  end
end




function FestivalActWriteLettersContactsCell:refresh()
  -- body
  if self.info.title ~= nil then return end
  for i,v in ipairs(self.info) do
       self.ui["m_sprSelect"..i]:setVisible(v.uid == self.controller.curContactUid)
  end
  
	 
end




return FestivalActWriteLettersContactsCell
