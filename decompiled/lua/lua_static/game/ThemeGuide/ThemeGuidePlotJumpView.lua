--主题导航 带剧情的跳转功能 这里与主线公用ccbi 如修改请注意




local ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local ThemeGuidePlotJumpView = class("ThemeGuidePlotJumpView", function( )
	  return PopupBaseView:create()
end)


local SPINE_TYPE ={
	start_story = "start_story", --开始
	end_story = "end_story",--结束动画
}

function  ThemeGuidePlotJumpView:ctor()
  
end
function ThemeGuidePlotJumpView:create(config)
	local view = ThemeGuidePlotJumpView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"ThemeGuideZhuxianView.ccbi",0,nil,true,{"onClickBtnTip",
    "onClickBtnHero","onClickBtnGet","onClickBtnFinish","onClickBtnReplay","onClickBtnJumpHero"})
	if view:initNode(config) then return view end
end
function ThemeGuidePlotJumpView:initNode( config ) 


    self.config = config
    
    self.spineType = ThemeGuideCtl:getPlotJump(self.config.id,1) and  SPINE_TYPE.end_story or SPINE_TYPE.start_story
  --  self.spineType = SPINE_TYPE.start_story
    --创建剧情
    self.juqingNode = Drequire("game.ThemeGuide.ThemeGuideJuqing"):create(self.ui.m_nodeAni:getContentSize())
    self.ui.m_nodeAni:addChild(self.juqingNode)
    --剧情播放是否完毕
    local gotype_para = string.split(config[self.spineType],"|")  
    self.startGuideID = gotype_para[1]
    self.juqingNode:setPlayAni({startGuideID = gotype_para[1],lastCallBack=function ()
        self:setJuqingLast()
    end,endCallBack=function ()
        self:setJuqingEnd()
    end})

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnFinish, getLang("160648"))
    return true
end
function ThemeGuidePlotJumpView:setJuqingEnd()
    
    self:refreshRedP()
    ThemeGuideCtl:setPlotJump(self.config.id,self.spineType ==  SPINE_TYPE.start_story and 1 or 2,true)
    self.ui.m_btnFinish:setVisible(true)
   -- √
end


function ThemeGuidePlotJumpView:hideIcon()
    self.ui.m_btnTip:setVisible( false)
    self.ui.m_nodeSpecial:setVisible( false)
    self.ui.m_btnGet:setVisible( false)
    self.ui.m_btnFinish:setVisible(false)
    self.ui.m_btnReplay:setVisible(false)
    self.ui.m_nodeJump:setVisible(false)
end
function ThemeGuidePlotJumpView:setJuqingLast()
    self.ui.m_btnFinish:setVisible(true)
end

function ThemeGuidePlotJumpView:onClickBtnTip()
    local view = Drequire("game.ThemeGuide.ThemeGuideZhuxianSign"):create(self.config)
    PopupViewController:addPopupView(view)
end
function ThemeGuidePlotJumpView:onClickBtnFinish()
    
    if self.spineType == SPINE_TYPE.start_story then
        -- body
        ThemeGuideCtl:JumpChangeView(self.config.id,false)
    end 
    
    PopupViewController:call("goBackPopupView")
end

function ThemeGuidePlotJumpView:onClickBtnGet()
   
end
function ThemeGuidePlotJumpView:onClickBtnReplay()
    if not self.juqingNode then return end
 
    local function confirm()
        self.ui.m_btnReplay:setEnabled(false)
        self:hideIcon()
        self.juqingNode:setPlayAni({startGuideID = self.startGuideID,endCallBack=function ()
            self:setJuqingEnd()
            self.ui.m_btnReplay:setEnabled(true)
        end})
	end
	
	YesNoDialog:call("showYesNoFun",getLang("684208"),cc.CallFunc:create(confirm),getLang("101274"), nil, getLang("cancel_btn_label"))

end
function ThemeGuidePlotJumpView:refreshRedP()
    local state,time = ThemeGuideCtl:getConfigState(self.config)
    local isVisible = state == 1 and not ThemeGuideCtl:getZhuxianSign()[self.config.id]
    self.ui.m_redPoint:setVisible(isVisible) 
end
function ThemeGuidePlotJumpView:onEnter( )
	self:setTitleName(getLang( self.config.activity_name))
   -- ThemeGuideCtl:getEvent('ThemeGuideCtl_refresh'):add(self.refreshRedP,self)
end
function ThemeGuidePlotJumpView:onExit( )
    ThemeGuideCtl:setPlotJump(self.config.id,self.spineType ==  SPINE_TYPE.start_story and 1 or 2,true)
  --  ThemeGuideCtl:getEvent('ThemeGuideCtl_refresh'):remove(self.refreshRedP,self)
end
return ThemeGuidePlotJumpView