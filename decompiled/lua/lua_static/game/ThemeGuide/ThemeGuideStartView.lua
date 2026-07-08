--进入地图后播放剧情 仅一次 这里与主线公用ccbi 如修改请注意




local ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local ThemeGuideStartView = class("ThemeGuideStartView", function( )
	  return PopupBaseView:create()
end)

function  ThemeGuideStartView:ctor()
  
end
function ThemeGuideStartView:create(config)
	local view = ThemeGuideStartView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"ThemeGuideZhuxianView.ccbi",0,nil,true,{"onClickBtnTip",
    "onClickBtnHero","onClickBtnGet","onClickBtnFinish","onClickBtnReplay","onClickBtnJumpHero"})
	if view:initNode(config) then return view end
end
function ThemeGuideStartView:initNode( config ) 


    self.config = config
    
    
    self.juqingNode = Drequire("game.ThemeGuide.ThemeGuideJuqing"):create(self.ui.m_nodeAni:getContentSize())
    self.ui.m_nodeAni:addChild(self.juqingNode)
    --剧情播放是否完毕
    local gotype_para = string.split(self.config.enter_plot,"|")  
    self.startGuideID = gotype_para[1]
    self.juqingNode:setPlayAni({startGuideID = gotype_para[1],lastCallBack=function ()
        self:setJuqingLast()
    end,endCallBack=function ()
        self:setJuqingEnd()
    end})

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnFinish,getLang("160648"))
    return true
end
function ThemeGuideStartView:setJuqingEnd()

    self.ui.m_btnFinish:setVisible(true)   -- √
end


function ThemeGuideStartView:hideIcon()
    self.ui.m_btnTip:setVisible( false)
    self.ui.m_nodeSpecial:setVisible( false)
    self.ui.m_btnGet:setVisible( false)
    self.ui.m_btnFinish:setVisible(false)
    self.ui.m_btnReplay:setVisible(false)
    self.ui.m_nodeJump:setVisible(false)
end
function ThemeGuideStartView:setJuqingLast()
    self.ui.m_btnFinish:setVisible(true)
end

function ThemeGuideStartView:onClickBtnTip()
    local view = Drequire("game.ThemeGuide.ThemeGuideZhuxianSign"):create(self.config)
    PopupViewController:addPopupView(view)
end
function ThemeGuideStartView:onClickBtnFinish()
    
    --发送移动请求
    self:call("closeSelf")
    -- PopupViewController:call("removePopupView", self)
end

function ThemeGuideStartView:onClickBtnGet()
   
end
function ThemeGuideStartView:onClickBtnReplay()
    

end
function ThemeGuideStartView:refreshRedP()
  
end
function ThemeGuideStartView:onEnter( )
    local  name = string.split(self.config.theme_name,"|")
	self:setTitleName(getLang(name[1]))
  
end
function ThemeGuideStartView:onExit( )
    
    local  viewPoint = {x = 1130,y = 1110}

	if  self.config.moveViewPoint and   self.config.moveViewPoint~="" then 
		local poitArray =  string.split( self.config.moveViewPoint,";")
		viewPoint.x = tonumber(poitArray[1] or "0")
		viewPoint.y = tonumber(poitArray[2] or "0")
	end 

    gNotifierCenter:trigger("MSG_PAGEVIEW_MOVE_TO_CENTER",viewPoint)
end
return ThemeGuideStartView