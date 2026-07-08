local RamadanMakePilafSuccessTip = class("RamadanMakePilafSuccessTip", function( )
	  return PopupBaseView:create()
end)

function  RamadanMakePilafSuccessTip:ctor(data)   

	self.data  = data
end

function RamadanMakePilafSuccessTip:create(data)
	local view = RamadanMakePilafSuccessTip.new(data)
	
	Drequire("game.activity.RamadanActivity.RamadanMakePilafSuccessTipNew_ui"):create(view, 0)
	

	if view:initNode() then return view end
end

function RamadanMakePilafSuccessTip:initNode( )
     registerTouchHandler(self)
	 if not self.data then return false end
	 if  self.data.name then
		self.ui.m_lbName:setString(getLang(self.data.name))
	 end
	 self.ui.m_picLevel:removeAllChildren()
	 self.ui.m_picDi:removeAllChildren()
	 if  self.data.levelPic then		
		self.ui.m_picLevel:addChild(CCLoadSprite:call("createSprite",self.data.levelPic))			
	 end
	 if self.data.levelBgPic then	
		self.ui.m_picDi:addChild(CCLoadSprite:call("createSprite",self.data.levelBgPic))				
	 end
	 if  self.data.isShare then
         self.ui.m_shareBtn:setVisible(self.data.isShare)
	 end
     self:showSpine()
	 return true
end

function RamadanMakePilafSuccessTip:showSpine()
    local utils = cc.FileUtils:getInstance()
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
    local json = dpath .. "huoji_PR.json"
    local atlas = dpath .. "sk_huoji.atlas"

	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
		MyPrint("animationObj added is ok ani_name  ","daiji")
		self.ui.m_pNodeSpine:addChild(self.animationObj,65535)
        self.animationObj:setAnimation(0, "end", true)
		self.animationObj:setPosition(ccp(0,0))
        self.animationObj:setScale(0.7)
		
	end
end


function RamadanMakePilafSuccessTip:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeLayer, x, y) then
		return true
	end
	return false
end


function RamadanMakePilafSuccessTip:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeLayer, x, y) then
		  PopupViewController:call("removePopupView", self)
	end
end


function RamadanMakePilafSuccessTip:onClickSure( ... )
	-- body
	if self.data.okFunc then
		self.data.okFunc()
	end
	PopupViewController:call("removePopupView", self)
end
function RamadanMakePilafSuccessTip:onClickShare( ... )
	-- body
    if self.data.dialog then
    local playerInfo = GlobalData:call("getPlayerInfo")
   
     	
	if playerInfo:call("isInAlliance") == false then
	    CCCommonUtilsForLua:call("flyHint", "", "", getLang("108105"))
	    return
	end
    local mineUid = playerInfo:getProperty("uid")
    local myAllianceId = playerInfo:call("getAllianceId")
    
    local param = 
    {
        key = "makeDumplingShare",
        uid = mineUid,
    }
    --回调参数
    local json = require("CommonLib.dkjson")
    local paramStr = json.encode(param)

    local tData = {
        channelType = 1,
        channelId = myAllianceId,
        content = self.data.dialog,
        post = 39,
        extra = 
        {
        	sourceType = 1,
            isShowHorn = 0,
            isSelfCanClick = 1,
            recordClickStatu = 0,
            contentInfo = 
            {
               contentType = 2,
               clickInfo =
                {
                    jumpType = 1,
                    param = paramStr,
                },
                replaceWords =
                {
                    {
                      content = tostring(self.data.para1),
                      contentType = 1,
                      color =  "#0000ff"
                    },
                    {
                     content = tostring(self.data.para2),
                     contentType = 1,
                     color =  "#0000ff"
                    },

                }

              
            }
        }
    }

    require("game.controller.ChatSharedController").onSharedChatDialogV2019(tData)
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("4100027"))
    end
end

function RamadanMakePilafSuccessTip:onEnter( )
   
end



function RamadanMakePilafSuccessTip:onExit( )
   
end




return RamadanMakePilafSuccessTip
