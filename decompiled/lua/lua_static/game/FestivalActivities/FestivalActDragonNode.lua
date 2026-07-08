---昔日巨龙王者界面
local FestivalActDragonNode = class("FestivalActDragonNode", cc.Layer)
function FestivalActDragonNode:ctor(actId, ccb_ui)
    CCLoadSprite:call("loadDynamicResourceByName", "DragonNode_face")
	ccb_ui = ccb_ui or "game.FestivalActivities.FestivalActDragonNode_ui"
	Drequire(ccb_ui):create(self, 0)
	self.controller = require("game.FestivalActivities.FestivalActDragonCtr").getInstance()
	self.actId = actId
  
end

function FestivalActDragonNode:create(actId, ccb_ui)
	local node = FestivalActDragonNode.new(actId, ccb_ui)
	if node:initNode() then return node end

end

function FestivalActDragonNode:initNode( )
    for i = 1, 3 do
        self:createEditBox(self.ui["m_nodeEditBox"..i],i)
    end
    self.desc = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "help")
    self.ui.m_btnHelp:setVisible(self.desc ~= "")
    self.curTag = 1
    self.controller:reqData()
    self.ui.m_lbx:setString("X")
    self.ui.m_lby:setString("Y")
    self.ui.m_btnHelp:setZOrder(100)
   
    return true
end

function FestivalActDragonNode:refreshUI()
  for i = 1, 2 do
      self.ui["m_btn"..i]:setEnabled(self.curTag ~= i)
      self.ui["m_node"..i]:setVisible(self.curTag == i)
  end
  --进度
   local scoreData = self.controller.scoreData[self.curTag]
    if scoreData then
       local parent = self.ui["m_nodePro"..self.curTag]
        local progressBarSize = parent:getContentSize()
        local viewWidth = progressBarSize.width - 60
       
         local progressView =
            createACommonProgressView(
            scoreData.award,
            scoreData.pro,
            function(one)
               self.controller:reqReward( scoreData.type,one.id,one.index)
            end,
            viewWidth
        )
        if  progressView then
            parent:removeAllChildren()
            progressView:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height * 0.35))
            parent:addChild(progressView)
        end
    end
    --奖励列表
   
    self.ui:setTableViewDataSource("m_tbView", self.controller.notice )
    self.ui.m_lbNotice:setVisible(#self.controller.notice == 0)
    self.ui.m_lbNotice:setString(getLang("52044974"))
    if self.curTag == 1 then
        --刷新
        local showTxt = ""
        local textconfig1 = "<s 16><c eef2a7ff>" 
        local textconfig2 = "<c ff0000ff>" 
        if  self.controller.findData then
            local findData = self.controller.findData
          
            local num = math.abs(findData.selfScore - findData.otherScore) + 1
            --52044937=第二名再找到{0}个就将超越你 52044936=再找到{0}个，排行榜前进一名
            local dialog = findData.selfRank == 1 and "52044937" or "52044936" 
           
            showTxt = textconfig1..getLang(dialog,table.concat({textconfig2,num,textconfig1}))
        else
            local data = self.controller.scoreData[1]
            local num = 0
            for i, v in ipairs (data.award) do
                if data.pro < v.target then
                    num = v.target - data.pro
                    break
                end
            end
            showTxt =  textconfig1..getLang("52044935",table.concat({textconfig2,num,textconfig1}))
        end
       
        self:refreshText(showTxt)
    end
    self.ui.m_btnDonate:setEnabled(self.controller.itemNum > 0)
    self.ui.m_btnFind:setEnabled(true)
    self.ui.m_lbleftNum:setString(getLang("52044933")..":"..self.controller.itemNum)
end
function FestivalActDragonNode:refreshText(text)
    if text == "" then return end
    if self.showText ~= text then
        self.showText = text
        self.ui.m_lbNode:removeAllChildren()
        local label = IFHyperlinkText:call("create",  self.showText,cc.size(self.ui.m_lbNode:getContentSize().width, 0))
        self.ui.m_lbNode:addChild( label)
        label:setAnchorPoint(ccp(0,0.5))
        label:setPosition(ccp(0,self.ui.m_lbNode:getContentSize().height/2))
       
    end
end

function FestivalActDragonNode:createEditBox(parent,i)
    --文本框
    local img = CCLoadSprite:call("createScale9Sprite",  "julong.png")  
    img:setAnchorPoint(0.5, 0.5)
    local editBox = "editBox"..i
    self[editBox] = cc.EditBox:create(parent:getContentSize(), img)  --输入框尺寸，背景图片
    self[editBox]:setPosition(parent:getContentSize().width / 2,parent:getContentSize().height / 2)
    self[editBox]:setAnchorPoint(cc.p(0.5,0.5))
    self[editBox]:setMaxLength(200)
    self[editBox]:setFontSize(tonumber(18))
    self[editBox]:setFontColor(cc.c3b(255,255,255))
    self[editBox]:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    self[editBox]:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
    
 
    parent:addChild( self[editBox])
end
function FestivalActDragonNode:onClickBtn(  pSender, event)
    local tag = pSender:getTag()
    if tag < 1 or tag >2 then return end
    if tag ~= self.curTag then
        self.curTag = tag
        self:refreshUI()
       
    end
end


function FestivalActDragonNode:onClickFind()
    local isNIl = false
    local param = {}
    for i = 1, 3 do
        local text =  self["editBox"..i]:getText()
         if text == "" then
            isNIl =true
            break
         else
             table.insert(param,text)
         end
    end
    if not isNIl then 
        self.ui.m_btnFind:setEnabled(false)
        local function callbackError()
             self.ui.m_btnFind:setEnabled(true)
        end
        table.insert(param,callbackError)
        self.controller:reqFind(unpack(param))
    else
        LuaController:flyHint("","",getLang("52044925")) 
    end
end
function FestivalActDragonNode:onClickDonate()
   
    if self.controller.itemNum > 0 then
        self.ui.m_btnDonate:setEnabled(false)
       self.controller:reqDonate()
    end
end

function FestivalActDragonNode:onClickBtnRank(pSender, event)
    local tag = pSender:getTag()
    if tag < 1 or tag > 2 then return end
    local type = tag == 1 and "OldDragonSearch" or "OldDragonKing"
    local view =  Drequire("game.FestivalActivities.FestivalActDragonRankView"):create(type,self.actId)
    PopupViewController:addPopupView(view)
end
function FestivalActDragonNode:onClickDetailBtn( ... )
	
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(self.desc))
	PopupViewController:addPopupView(view)
	
end

function FestivalActDragonNode:onEnter( )
    registerScriptObserver(self, self.refreshUI, "FestivalActDragon_refresh") 
   
end

function FestivalActDragonNode:onExit( )
	 unregisterScriptObserver(self, "FestivalActDragon_refresh")
    
end




return FestivalActDragonNode