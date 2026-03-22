import speedtest

# Speed test
st = speedtest.Speedtest()

# Download Speed
ds = st.download()

# Upload speed
us = st.upload()

print(ds)
print(us)

