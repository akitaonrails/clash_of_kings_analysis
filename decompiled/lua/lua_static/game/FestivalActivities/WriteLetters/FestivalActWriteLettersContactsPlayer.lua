local FestivalActWriteLettersContactsPlayer = class("FestivalActWriteLettersContactsPlayer", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)





function FestivalActWriteLettersContactsPlayer:create(info)
	local cell = FestivalActWriteLettersContactsPlayer.new()
    Drequire("game.FestivalActivities.WriteLetters.FestivalActWriteLettersContactsPlayer_ui"):create(cell)
    cell:refreshCell(info)
    return cell	
end
	
function FestivalActWriteLettersContactsPlayer:ctor()
	 self.controller = require("game.FestivalActivities.WriteLetters.FestivalActWriteLettersCtr").getInstance()
	
end
function  FestivalActWriteLettersContactsPlayer:touchFunc( ... )
  -- body
end

function FestivalActWriteLettersContactsPlayer:refreshCell(info)
 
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


function FestivalActWriteLettersContactsPlayer:onTouchBegan( x,y )
  for i,v in ipairs( self.info) do
    if  touchInside(self.ui["m_sprBg"..i], x, y) then
      return true
    end
  end
  
  return false
end

function FestivalActWriteLettersContactsPlayer:onTouchEnded( x,y )

  for i,v in ipairs( self.info) do
    if  touchInside(self.ui["m_sprBg"..i], x, y) and  self.controller.curContactUid ~= v.uid then
        self.controller.curContactUid = v.uid
         CCSafeNotificationCenter:postNotification("FestivalActWriteLettersContactsPlayer_touch")
    end
  end
end

  function FestivalActWriteLettersContactsPlayer:onClickSelect( pSender, event)
     local tag = tolua.cast(pSender,"cc.Node"):getTag()

      if tag < 1 and tag > #self.info  then return end

      if  self.controller.curContactUid == self.info[tag].uid then return end
          
      
      self.controller.curContactUid = self.info[tag].uid
      self.controller.curContactName = self.info[tag].name
      CCSafeNotificationCenter:postNotification("FestivalActWriteLettersContactsPlayer_touch")
      
  end






function FestivalActWriteLettersContactsPlayer:refresh()
  -- body

  for i,v in ipairs(self.info) do
       self.ui["m_sprSelect"..i]:setVisible(v.uid == self.controller.curContactUid)
  end
  
	 
end


function FestivalActWriteLettersContactsPlayer:onEnter()
     registerScriptObserver(self, self.refresh, "FestivalActWriteLettersContactsPlayer_touch")
end

function FestivalActWriteLettersContactsPlayer:onExit()	
	   unregisterScriptObserver(self, "FestivalActWriteLettersContactsPlayer_touch")


end







return FestivalActWriteLettersContactsPlayer
