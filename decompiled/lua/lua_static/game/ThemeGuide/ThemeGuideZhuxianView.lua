--主题导航 倒计时
local ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local ThemeGuideZhuxianView = class("ThemeGuideZhuxianView", function( )
	  return PopupBaseView:create()
end)
function  ThemeGuideZhuxianView:ctor()
  
    
end
function ThemeGuideZhuxianView:create(config)
	local view = ThemeGuideZhuxianView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"ThemeGuideZhuxianView.ccbi",0,nil,true,{"onClickBtnTip",
    "onClickBtnHero","onClickBtnGet","onClickBtnFinish","onClickBtnReplay","onClickBtnJumpHero"})
	if view:initNode(config) then return view end
end
function ThemeGuideZhuxianView:initNode( config ) 
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang("104944",""))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnFinish, getLang("160648"))
    self.config = config
    if config.special_para ~= "" then
        self.para = string.split(config.special_para,";")
    end

    self:refreshJumpView()
    --创建剧情
    self.juqingNode = Drequire("game.ThemeGuide.ThemeGuideJuqing"):create(self.ui.m_nodeAni:getContentSize())
    self.ui.m_nodeAni:addChild(self.juqingNode)
    --剧情播放是否完毕
    local isGuideFinish = ThemeGuideCtl:getLocalRecord(config.id)
    local gotype_para = string.split(config.gotype_para,"|")
   
    self.startGuideID = gotype_para[1]

    if isGuideFinish == true then
        --已经播放结束，直接播放常驻动画
       self.juqingNode:setPlayAni({spineGuideID = gotype_para[2]})
       self:setJuqingEnd()
       return true
    end
    self.juqingNode:setPlayAni({startGuideID = gotype_para[1],lastCallBack=function ()
        self:setJuqingLast()
    end,endCallBack=function ()
        self:setJuqingEnd()
    end})

    
    return true
end
function ThemeGuideZhuxianView:setJuqingEnd()

    self.ui.m_btnTip:setVisible( true)
    self.ui.m_btnReplay:setVisible(true)
    self.ui.m_nodeSpecial:setVisible(self:isUpdateView(1))
    self.ui.m_btnGet:setVisible(self:isUpdateView(1))
    self.ui.m_btnFinish:setVisible(false)
    self.ui.m_nodeJump:setVisible(self:isUpdateView(2))
    self:refreshRedP()
    ThemeGuideCtl:setLocalRecord(self.config.id,true)
end

function ThemeGuideZhuxianView:isUpdateView(specialValue) --根据specialValue 至0判断是否现实
    -- body
    return  (self.config.special_para ~= nil and  self.para ~= nil)  and   tonumber(self.para[1])  ==  specialValue
end

function ThemeGuideZhuxianView:refreshJumpView()
    -- body

      if self:isUpdateView(2) then
        
        --这里加载一下资源，防止找不到
        CCLoadSprite:call("loadDynamicResourceByName", "kings_biography_face") 
        CCLoadSprite:call("loadDynamicResourceByName", "kings_biography_face1")
        CCLoadSprite:call("loadDynamicResourceByName", "kings_biography_face2")
            -- body
            -- 2:22 2位跳转 22位书的类型
        local type =  (self.para[2] and self.para[2] ~="") and tonumber(self.para[2]) or 22
        local pic =   ThemeGuideCtl:getBooKView(type)
        local name =  (pic and pic ~="")   and pic or "Icon_biography_book_Dunhuang"

        local frame = CCLoadSprite:call("getSF", name .. ".png")
		if frame then
            self.ui.m_pButtonImage:setSpriteFrame(frame)
          --  self.ui.m_pButtonImage:setScale(0.35)
		end
      else 
        self.ui.m_nodeJump:setVisible(false)
      end
end

function ThemeGuideZhuxianView:onClickBtnJumpHero()
    -- body

      if self:isUpdateView(2) then
        -- body
          
        if self.para[1]  and  tonumber(self.para[1]) == 2 then
            -- body
            CCLoadSprite:call("loadDynamicResourceByName", "kings_biography_face")
            CCLoadSprite:call("loadDynamicResourceByName", "kings_biography_face1")
            CCLoadSprite:call("loadDynamicResourceByName", "kings_biography_face2")
            CCLoadSprite:call("loadDynamicResourceByName", "goods")
            CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
            CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon")
            
            
            local type =  (self.para[2] and self.para[2] ~="") and tonumber(self.para[2]) or 22
            local  kingCtl = require("game.activity.KingBiography.KingBiographyController"):getInstance()
            if  kingCtl.isOpen() then 
                 local view = Drequire("game.activity.KingBiography.KingBiographyBookView"):create(type)
                if view then
                    PopupViewController:call("addPopupInView", view)
                end

            else
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
                
            end
           
        end
      
     
      end
end

function ThemeGuideZhuxianView:hideIcon()
    self.ui.m_btnTip:setVisible( false)
    self.ui.m_nodeSpecial:setVisible( false)
    self.ui.m_btnGet:setVisible( false)
    self.ui.m_btnFinish:setVisible(false)
    self.ui.m_btnReplay:setVisible(false)
    self.ui.m_nodeJump:setVisible(false)
end
function ThemeGuideZhuxianView:setJuqingLast()
    self.ui.m_btnFinish:setVisible(true)
end
function ThemeGuideZhuxianView:onClickBtnHero()
    if self.para[1] == "1" then
        local lua_path = "game.hero.NewUI_v2.HeroMainView"
        local datalist =
        {
            [1] = self.para[2] 
        }
        local view = Drequire(lua_path):create(self.para[2] , datalist, true, true)
        PopupViewController:addPopupInView(view)
    end

end
function ThemeGuideZhuxianView:onClickBtnTip()
    local view = Drequire("game.ThemeGuide.ThemeGuideZhuxianSign"):create(self.config)
    PopupViewController:addPopupView(view)
end
function ThemeGuideZhuxianView:onClickBtnFinish()
    self:setJuqingEnd()
    self:onClickBtnTip()
    if self.juqingNode then
        self.juqingNode:setGuideEnd()
    end
end

function ThemeGuideZhuxianView:onClickBtnGet()
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.para[3])
	if view then
		PopupViewController:call("addPopupView", view)
    end
end
function ThemeGuideZhuxianView:onClickBtnReplay()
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
function ThemeGuideZhuxianView:refreshRedP()
    local state,time = ThemeGuideCtl:getConfigState(self.config)
    local isVisible = state == 1 and not ThemeGuideCtl:getZhuxianSign()[self.config.id]
    self.ui.m_redPoint:setVisible(isVisible) 
end
function ThemeGuideZhuxianView:onEnter( )
	self:setTitleName(getLang( self.config.activity_name))
    ThemeGuideCtl:getEvent('ThemeGuideCtl_refresh'):add(self.refreshRedP,self)
end
function ThemeGuideZhuxianView:onExit( )
   
    ThemeGuideCtl:getEvent('ThemeGuideCtl_refresh'):remove(self.refreshRedP,self)
end
return ThemeGuideZhuxianView