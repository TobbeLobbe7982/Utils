import speedtest
import os
from datetime import datetime

import urllib.parse
import urllib.request

import json

strImportFile = 'SendConnectValues.txt';

def GetTime(Row):
    dt        = datetime.now()
    dt_string = dt.strftime("%Y-%m-%d %H:%M:%S")    
#strTime = Row[0:14]
    return dt_string;

def SendData(strTime,strID,strPingValue,strDownloadValue,strUploadValue):
#    print("Send: " + strTime + " " + strID + " " + strValue + " " + strValueType);
    data = {};
    data['timestamp'] = strTime;
    data['id']   = strID;
    data['ping'] = strPingValue;
    data['down'] = strDownloadValue;
    data['up']   = strUploadValue;
    ImportFile = open(strImportFile,"a");
    ImportFile.write(strTime + "," + strID + "," + strPingValue + "," + strDownloadValue + "," + strUploadValue + "\n");
    ImportFile.close()
    url_values = urllib.parse.urlencode(data)
#    print(url_values)  # The order may differ from below.
    url = 'http://minmelodifestival.se/iot/save_broadband_act.php'
    full_url = url + '?' + url_values
    data = urllib.request.urlopen(full_url)
#    time.sleep(1)
    print(full_url);
    return 0;


# Set DevID
strID = '4000';

# Speed test
st = speedtest.Speedtest();

# Best server
st.get_best_server();

# Ping
strPingValue = str(round(st.results.ping,2));
print(strPingValue);

# Download Speed
ds = str(round(st.download()/(1024*1024),2));
print(ds);

# Upload speed
us = str(round(st.upload()/(1024*1024),2));
print(us);

strTime = GetTime('Hej');
print(strTime);

SendData(strTime,strID,strPingValue,ds,us)

