--对话得积分ui  
local  ThemeGuideKingCtl = require("game.ThemeGuide.ThemeGuideKing.ThemeGuideKingCtl").getInstance()

local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local ThemeGuideKingDialogueView = class("ThemeGuideKingDialogueView", function( )
	  return PopupBaseView:create()
end)

function  ThemeGuideKingDialogueView:ctor()
  
end
function ThemeGuideKingDialogueView:create(npcId)
	local view = ThemeGuideKingDialogueView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"ThemeGuideKingDialogueView.ccbi",0,nil,true,{"onButtonNext","onButtonExit","onButtonFinish"})
	if view:initNode(npcId) then return view end
end
function ThemeGuideKingDialogueView:initNode( npcId ) 

    
    ButtonSmoker:setText(self.ui.m_pButtonFinsih, "684619")
    ButtonSmoker:setText(self.ui.m_pControlButton7, "684617")
    ButtonSmoker:setText(self.ui.m_pControlButton6, "684618")

    self.ui.m_pLabelTTF10:setString(getLang("684620"))
    
    self.npcId = npcId
    self.ui.m_pNodebutton:setVisible(false)
    
    self.juqingNode = Drequire("game.ThemeGuide.ThemeGuideKing.ThemeGuideKingJuqing"):create(self.ui.m_nodeAni:getContentSize())
    self.ui.m_nodeAni:addChild(self.juqingNode)
    --剧情播放是否完毕
    self.chatId =  ThemeGuideKingCtl:getChatId(self.npcId,self.chatId or "")

    self.ui.m_pLabelTTF9:setString("npcId = "..self.npcId.." | chatId = "..self.chatId )
    
    self.juqingNode:setPlayAni({startGuideID = self.chatId ,lastCallBack=function ()
        self:setJuqingLast()
    end,endCallBack=function ()
        self:setJuqingEnd()
    end})

    return true
end
function ThemeGuideKingDialogueView:setJuqingEnd()
    
 
end


function ThemeGuideKingDialogueView:updateButton()
   
    self.ui.m_pNodebutton:setVisible(true)
    local timesMax = tonumber(ThemeGuideKingCtl:getChatTimes()) 
    local curTimes = tonumber(ThemeGuideKingCtl.currentChatNum)
    
    local dsTimes  = (timesMax - curTimes) < 0 and 0 or (timesMax - curTimes)

    self.ui.m_pButtonFinsih:setVisible(dsTimes == 0)
    self.ui.m_pNodeTowButton:setVisible(dsTimes ~= 0)
    
    --   self.ui.m_pButtonFinsih:setVisible(false)
    -- self.ui.m_pNodeTowButton:setVisible(true)

    -- local px =  self.ui.m_pNode13:getPositionX()
    -- local py =  self.ui.m_pNode13:getPositionY()
    
    local scores = ThemeGuideKingCtl:getChatScore()
    
    local score = scores[self.npcId]
    -- local buffer =  (self.npcId == ThemeGuideKingCtl.npcId) and ThemeGuideKingCtl:getNpcBuff(ThemeGuideKingCtl.npcId)/100 or nil

    --  if buffer then 
    --     score = score.."(+"..  math.floor(tonumber(score)  * buffer).. ")"
    --  end 
     local node = self:getResTextNode(score,ccp(0,0))
     self.ui.m_pNode13:addChild(node)
end 

function ThemeGuideKingDialogueView:getResTextNode(num,pos)
 
    local lbl = CCLabel:create()
    lbl:setSystemFontSize(30)
    lbl:setAnchorPoint(cc.p(0.5, 0.5))
    lbl:setColor(cc.c3b(0,255,0))
    lbl:setPosition(pos)
    lbl:setString('+'..(num or ""))
   
    --动画
   
    local function callBack()
        lbl:removeFromParent()
    end
   
    local moveto = cc.MoveTo:create(1, cc.p(pos.x, pos.y + 200))
    local func = cc.CallFunc:create(callBack)
    local fade_out = cc.FadeOut:create(0.55)
    local sequence = cc.Sequence:create(moveto,fade_out,func)
    lbl:runAction(sequence)
    return lbl
    
   end

function ThemeGuideKingDialogueView:setJuqingLast()

 

    ThemeGuideKingCtl:requestTGKNpcchat(self.npcId)
   
end


function ThemeGuideKingDialogueView:onButtonExit()
    
    --发送移动请求
    PopupViewController:call("goBackPopupView") 
    -- PopupViewController:call("removePopupView", self)
end

function ThemeGuideKingDialogueView:onButtonFinish()
    
    --发送移动请求
    PopupViewController:call("goBackPopupView") 
    -- PopupViewController:call("removePopupView", self)
end


function ThemeGuideKingDialogueView:onButtonNext()
    
    self.ui.m_pNodebutton:setVisible(false)
    self.chatId =   ThemeGuideKingCtl:getChatId(self.npcId,self.chatId or "")

    self.ui.m_pLabelTTF9:setString("npcId = "..self.npcId.." | chatId = "..self.chatId )
    self.juqingNode:nextPlayAni( self.chatId )


end
function ThemeGuideKingDialogueView:onEnter( )
   
    gNotifierCenter:listen("msg_updateNpcChat", self.updateButton, self) -- 矿点解锁动画 
    
end
function ThemeGuideKingDialogueView:onExit( )
    
    gNotifierCenter:ignore("msg_updateNpcChat", self.updateButton, self)
end
return ThemeGuideKingDialogueView