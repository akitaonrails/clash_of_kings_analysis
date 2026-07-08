--对战棋我方选择 包括上阵棋子选择，查看棋子说明，战报播放

local GameChessDownView = class("GameChessDownView", cc.Node)

local GameChessWarNewsCell = class("GameChessWarNewsCell", cc.Node)

local Controller = require("game.GameChess.GameChessController").getInstance()
function GameChessDownView:create(clickCallBack)
    local view = GameChessDownView.new(chessType,clickCallBack)
    
    Drequire("game.GameChess.GameChessDownView_ui"):create(view, 0)
    view:initView(clickCallBack)
    return view
end
function GameChessDownView:initView(clickCallBack)
    self:registerTouch()
     self.clickCallBack = clickCallBack
     self.ui.m_nodeChessTip:setVisible(false)
     self:createSelectChess()
     self:createWarNews()
end
function GameChessDownView:createSelectChess()
    self.selectChess = {}
    local index = 0
  
    for k,v in pairs(Controller.chessPieceXml) do
        index = index + 1
         local chess = Drequire("game.GameChess.GameChessPieceCell"):create(v,function(type)
            local lastSelect = self.curSelectChess
             if lastSelect ~= type then
                             --更新按钮状态
               if  self.selectChess[lastSelect] then
                   self.selectChess[lastSelect]:setSelect(false)
               end
               self.curSelectChess = type
               self.clickCallBack(type)
               --展示说明界面
                self.ui.m_nodeChessTip:setVisible(true)
                self:refreshTip(v)

             end

            end)
         
        self.ui.m_nodeChessSelect:addChild(chess)
        chess:setPosition((index-1)*73,0)
        self.selectChess[index] = chess
    end
  
end
function GameChessDownView:registerTouch( ... )
    -- body
       local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
          -- self:onTouchEnded(x, y)
        end
     end
    
     self.ui.m_layer:registerScriptTouchHandler(touchHandle)
     self.ui.m_layer:setTouchEnabled(true)
     self.ui.m_layer:setSwallowsTouches(true)
  
end

function GameChessDownView:onTouchBegan( x,y )
    if touchInside( self.ui.m_layer, x, y) then
       return true
    end
    return false

end
function GameChessDownView:refreshTip( chessxml )
      local sf = CCLoadSprite:call("getSF", (chessxml.ad or "")..".png")
      self.ui.m_sprChessAD:setSpriteFrame(sf)
      for i=1,3 do
          local skillId = chessxml["skill"..i] or "0"
          local skillxml = Controller.chessSkillXml[skillId]
          local name = skillxml.name == "Buff" and "Buff" or getLang(skillxml.name)
           self.ui["m_lbSkillName"..i]:setString(name)
           self.ui["m_lbSkill"..i]:setString(getLang(skillxml.desc))
          
      end
      self.ui.m_lbMaxAttck:setString(chessxml.maxAttack or "")
      self.ui.m_lbMaxHp:setString(chessxml.maxHp or "")
end

function GameChessDownView:createWarNews( ... )
      
    self.scrollView = cc.ScrollView:create()
    self.viewSize = self.ui.m_nodeWarNews:getContentSize()
   
    self.scrollView:setViewSize(self.viewSize)
    self.scrollView:setPosition(CCPoint(0,0))
    self.scrollView:setScale(1.0)
    self.scrollView:ignoreAnchorPointForPosition(true)
    self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.scrollView:setClippingToBounds(true)
    self.scrollView:setBounceable(true)
    self.scrollView:setSwallowsTouches(true)
    self.ui.m_nodeWarNews:addChild(self.scrollView)  

    self.height = 0

end
function GameChessDownView:playWarNews( ref)
      if ref and ref:getCString() == "" then return end
      local index = tonumber(ref:getCString())
      local data =  Controller.fightActionData[index]
      if not data then return end
      --创建一条战报
   
      local cell =  GameChessWarNewsCell:create(data)
      cell:setAnchorPoint(0,0)
      self.scrollView:addChild(cell)
       cell:setPosition(0, self.height)
      local cellHeight = cell:getHeight()
      self.height =  self.height + cellHeight
      self.scrollView:setContentSize(cc.size( self.viewSize.width, self.height))
      self.scrollView:setContentOffset(cc.p(0,  self.viewSize.height - self.height))
     
end

function GameChessDownView:onClickClose()
     self.ui.m_nodeChessTip:setVisible(false)
end



function GameChessDownView:onEnter()
       registerScriptObserver(self, self.playWarNews, "GameChess_playWarNews")
end

function GameChessDownView:onExit()
     unregisterScriptObserver(self, "GameChess_playWarNews")
end
--------------------战报cell   GameChessWarNewsCell--------------------
function GameChessWarNewsCell:create(data)
    local cell = GameChessWarNewsCell.new(data)
    cell:initCell(data)
    return cell
end
--52045212=发动@对@造成{0}点伤害  1
--52045213=发动@对@造成{0}点伤害，被闪避  2
--52045214=发动@对@造成{0}点伤害，被反弹伤害{1}  3
function  GameChessWarNewsCell:initCell(data)
   local tap = 5
   self.picSize = 40
   self.hurts = {}
   self.hurtFantan = ""
   self.dialogId = ""
   self.hurtChessId = {}
   self:getDescData(data)
   local hurtStr = ""
   for i,v in ipairs(self.hurts) do
      
       if i ~= #self.hurts then
          hurtStr = hurtStr..v..","
       else
          hurtStr = hurtStr..v
       end 
      
   end
   local text = getLang(self.dialogId, hurtStr,self.hurtFantan)
   local temp = string.split(text,"@")

   local pic1 = self:creatChess(data.chessId)
   local chessskillxml = Controller.chessSkillXml[data.skillId or "0"]
   local pic2 =  CCLoadSprite:call("createSprite", chessskillxml.icon..".png")
   pic2:setScale(0.5)
   pic2:setAnchorPoint(ccp(0,0))
 
   local pic3 = cc.Node:create()
   pic3:setContentSize(cc.size((self.picSize )* #self.hurtChessId,self.picSize))
   for i,v in ipairs(self.hurtChessId) do
       local node =  self:creatChess(v)
       pic3:addChild(node)
      
       node:setPosition(ccp((i-1)* (self.picSize),0))
    end
    
    local pics = {pic1,pic2,pic3}
    local width = 0
    --第几轮
    local roundLB = cc.Label:createWithSystemFont(table.concat({"R",Controller.round,":"}), "Helvetica", 20)
    roundLB:setAnchorPoint(0,0)
    self:addChild(roundLB)
    roundLB:setPosition(ccp(width ,0))
    width = width + roundLB:getContentSize().width + tap
    --在dialog中插入图片
    for i,v in ipairs(temp) do
        if pics[i] then
            local item =pics[i]
            self:addChild(item)
            item:setPosition(ccp(width,0))
            width = width +  item:getBoundingBox().width + tap
            local label = cc.Label:createWithSystemFont(v, "Helvetica", 20)
            label:setAnchorPoint(0,0)
            self:addChild(label)
            label:setPosition(ccp(width ,0))
             width = width + label:getContentSize().width + tap
        end
    end
end
function GameChessWarNewsCell:getHeight()
      return 60
end
function GameChessWarNewsCell:getDescData(data)
    self.dialogId = "52045212"

    if not table.isNilOrEmpty(data.targets) then
         for i,v in ipairs(data.targets) do
            
            if  v.effectType == 3 or v.effectType == 4 then
                table.insert(self.hurtChessId,v.chessId)
                table.insert(self.hurts,v.value)
             elseif v.effectType == 5 then
                --5闪避  
                table.insert(self.hurtChessId,v.chessId)
                 self.dialogId = "52045213"
                 table.insert(self.hurts,0)
            elseif  v.effectType == 6 then
                --6反弹伤害
                self.dialogId = "52045214"
                self.hurtFantan = v.value
              
             end
        end
    end
   
end
function GameChessWarNewsCell:creatChess( id )
    local chessData = Controller.fightChessData[id]
    local chessxml = Controller.chessPieceXml[chessData.chessType]
    local row = tonumber(chessData.row) + 1
    local  col = tonumber(chessData.col) + 1
    local layerColor = CCLoadSprite:call("createSprite","pos"..row.."bg.png") 
    layerColor:setContentSize(cc.size(self.picSize,self.picSize))
    layerColor:setAnchorPoint(0,0)
    
    local pic =  CCLoadSprite:call("createSprite", chessxml.icon..".png")
    layerColor:addChild(pic)
     pic:setScale(0.5)
     pic:setPosition(ccp(self.picSize/2,self.picSize/2))

     local  text = cc.Label:createWithSystemFont(col, "Helvetica", 18)
     layerColor:addChild(text)
     text:setAnchorPoint(1,1)
     text:setPosition(ccp(10,self.picSize))
     local color = chessData.posIndex == 1 and ccc3(0,0,0) or ccc3(255,255,255)
 
     text:setColor(color)
     
    return layerColor
end

return GameChessDownView
